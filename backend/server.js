require('dotenv').config()
const express = require('express')
const bodyParser = require('body-parser')
const cors = require('cors')
const bcrypt = require('bcrypt')
const jwt = require('jsonwebtoken')
const { Pool } = require('pg')

const ADMIN_TOKEN = process.env.ADMIN_TOKEN || 'devtoken'
const JWT_SECRET = process.env.JWT_SECRET || 'devsecret'
const TOKEN_TTL = process.env.JWT_TTL || '7d'
const SALT_ROUNDS = parseInt(process.env.BCRYPT_SALT_ROUNDS || '10', 10)
const PORT = process.env.PORT || 3000
const isProduction = process.env.NODE_ENV === 'production' || Boolean(process.env.RENDER)

const poolConfig = process.env.DATABASE_URL
  ? {
      connectionString: process.env.DATABASE_URL,
      ssl: isProduction ? { rejectUnauthorized: false } : false,
    }
  : {
      host: process.env.PGHOST || 'localhost',
      port: parseInt(process.env.PGPORT || '5432', 10),
      database: process.env.PGDATABASE || 'fantansia',
      user: process.env.PGUSER || 'postgres',
      password: process.env.PGPASSWORD || 'postgres',
      ssl: isProduction ? { rejectUnauthorized: false } : false,
    }

const pool = new Pool(poolConfig)

function makeId(prefix='id') { return prefix + '-' + Date.now().toString(36) + '-' + Math.random().toString(36).slice(2,8) }

function normalizeUserRow(row) {
  if (!row) return null
  return {
    id: row.id,
    displayName: row.displayname ?? row.displayName,
    email: row.email,
    phoneNumber: row.phonenumber ?? row.phoneNumber,
    birthdate: row.birthdate,
    bio: row.bio,
    gender: row.gender,
    pictureUrls: row.pictureurls ?? row.pictureUrls ?? [],
    latitude: row.latitude,
    longitude: row.longitude,
    locationName: row.locationname ?? row.locationName,
    interests: row.interests ?? [],
    preferredGenders: row.preferredgenders ?? [],
    preferredGoals: row.preferredgoals ?? [],
    maxDistance: row.maxdistance,
    relationshipGoal: row.relationshipgoal ?? row.relationshipGoal,
    showDistance: row.showdistance ?? true,
    verifiedEmail: row.verifiedemail ?? false,
    verifiedPhone: row.verifiedphone ?? false,
    verifiedAge: row.verifiedage ?? false,
    photoVerified: row.photoverified ?? false,
    isOnline: row.isonline ?? false,
    lastSeen: row.lastseen ?? row.lastSeen,
    status: row.status,
    role: row.role ?? 'user',
    createdAt: row.createdat ?? row.createdAt,
  }
}

function asyncHandler(fn) {
  return (req, res, next) => Promise.resolve(fn(req, res, next)).catch(next)
}

function signToken(user) {
  return jwt.sign(
    {
      sub: user.id,
      email: user.email || user.mail || null,
      phone: user.phoneNumber || user.phonenumber || user.phone || null,
      role: user.role || 'user',
    },
    JWT_SECRET,
    { expiresIn: TOKEN_TTL }
  )
}

function getAuthToken(req) {
  const auth = req.headers['authorization'] || ''
  if (!auth.startsWith('Bearer ')) return null
  return auth.slice(7)
}

function calculateDistanceKm(lat1, lon1, lat2, lon2) {
  const toRad = (value) => value * Math.PI / 180
  const R = 6371
  const dLat = toRad(lat2 - lat1)
  const dLon = toRad(lon2 - lon1)
  const a = Math.sin(dLat / 2) * Math.sin(dLat / 2) +
    Math.cos(toRad(lat1)) * Math.cos(toRad(lat2)) *
    Math.sin(dLon / 2) * Math.sin(dLon / 2)
  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a))
  return R * c
}

async function authenticate(req, res, next) {
  const token = getAuthToken(req)
  if (!token) return res.status(401).json({ error: 'missing authorization' })

  try {
    const payload = jwt.verify(token, JWT_SECRET)
    req.user = payload
    next()
  } catch (err) {
    return res.status(401).json({ error: 'invalid_token' })
  }
}

const app = express()
app.use(cors({ origin: process.env.CORS_ORIGIN || '*' }))
app.use(bodyParser.json())

function requireAdmin(req, res, next) {
  const auth = req.headers['authorization'] || ''
  if (!auth.startsWith('Bearer ')) return res.status(401).json({ error: 'missing authorization' })
  const token = auth.slice(7)
  if (token !== ADMIN_TOKEN) return res.status(403).json({ error: 'forbidden' })
  next()
}

async function recordAudit(actor, action, details) {
  const entry = { id: makeId('a'), actor: actor || 'system', action, details: JSON.stringify(details||{}), timestamp: new Date().toISOString() }
  await pool.query(
    'INSERT INTO audit (id, actor, action, details, timestamp) VALUES ($1,$2,$3,$4,$5)',
    [entry.id, entry.actor, entry.action, entry.details, entry.timestamp]
  )
}

app.get('/api/ping', (req, res) => res.json({ ok: true }))

async function ensureSchema() {
  await pool.query(`
    CREATE TABLE IF NOT EXISTS users (
      id TEXT PRIMARY KEY,
      displayName TEXT,
      email TEXT UNIQUE,
      passwordHash TEXT,
      phoneNumber TEXT,
      birthdate TEXT,
      bio TEXT,
      gender TEXT,
      pictureUrls JSONB,
      latitude FLOAT,
      longitude FLOAT,
      locationName TEXT,
      interests JSONB,
      preferredGenders JSONB,
      preferredGoals JSONB,
      maxDistance INT,
      relationshipGoal TEXT,
      showDistance BOOLEAN DEFAULT TRUE,
      verifiedEmail BOOLEAN DEFAULT FALSE,
      verifiedPhone BOOLEAN DEFAULT FALSE,
      verifiedAge BOOLEAN DEFAULT FALSE,
      photoVerified BOOLEAN DEFAULT FALSE,
      isOnline BOOLEAN DEFAULT FALSE,
      lastSeen TIMESTAMPTZ,
      status TEXT DEFAULT 'active',
      role TEXT DEFAULT 'user',
      createdAt TIMESTAMPTZ
    );
    ALTER TABLE users ADD COLUMN IF NOT EXISTS passwordHash TEXT;
    ALTER TABLE users ADD COLUMN IF NOT EXISTS role TEXT DEFAULT 'user';
    ALTER TABLE users ADD COLUMN IF NOT EXISTS pictureUrls JSONB;
    ALTER TABLE users ADD COLUMN IF NOT EXISTS latitude FLOAT;
    ALTER TABLE users ADD COLUMN IF NOT EXISTS longitude FLOAT;
    ALTER TABLE users ADD COLUMN IF NOT EXISTS locationName TEXT;
    ALTER TABLE users ADD COLUMN IF NOT EXISTS interests JSONB DEFAULT '[]';
    ALTER TABLE users ADD COLUMN IF NOT EXISTS preferredGenders JSONB DEFAULT '[]';
    ALTER TABLE users ADD COLUMN IF NOT EXISTS preferredGoals JSONB DEFAULT '[]';
    ALTER TABLE users ADD COLUMN IF NOT EXISTS maxDistance INT;
    ALTER TABLE users ADD COLUMN IF NOT EXISTS relationshipGoal TEXT;
    ALTER TABLE users ADD COLUMN IF NOT EXISTS showDistance BOOLEAN DEFAULT TRUE;
    ALTER TABLE users ADD COLUMN IF NOT EXISTS verifiedEmail BOOLEAN DEFAULT FALSE;
    ALTER TABLE users ADD COLUMN IF NOT EXISTS verifiedPhone BOOLEAN DEFAULT FALSE;
    ALTER TABLE users ADD COLUMN IF NOT EXISTS verifiedAge BOOLEAN DEFAULT FALSE;
    ALTER TABLE users ADD COLUMN IF NOT EXISTS photoVerified BOOLEAN DEFAULT FALSE;
    ALTER TABLE users ADD COLUMN IF NOT EXISTS isOnline BOOLEAN DEFAULT FALSE;
    ALTER TABLE users ADD COLUMN IF NOT EXISTS lastSeen TIMESTAMPTZ;
    ALTER TABLE users ADD COLUMN IF NOT EXISTS status TEXT DEFAULT 'active';
    ALTER TABLE users ADD COLUMN IF NOT EXISTS createdAt TIMESTAMPTZ;
    CREATE TABLE IF NOT EXISTS swipes (
      id TEXT PRIMARY KEY,
      swiperId TEXT,
      swipedUserId TEXT,
      action TEXT,
      createdAt TIMESTAMPTZ
    );
    CREATE TABLE IF NOT EXISTS favorites (
      id TEXT PRIMARY KEY,
      userId TEXT,
      favoriteUserId TEXT,
      createdAt TIMESTAMPTZ,
      UNIQUE(userId, favoriteUserId)
    );
    CREATE TABLE IF NOT EXISTS matches (
      id TEXT PRIMARY KEY,
      userA TEXT,
      userB TEXT,
      status TEXT,
      createdAt TIMESTAMPTZ
    );
    CREATE TABLE IF NOT EXISTS chats (
      id TEXT PRIMARY KEY,
      participants JSONB,
      createdAt TIMESTAMPTZ
    );
    CREATE TABLE IF NOT EXISTS messages (
      id TEXT PRIMARY KEY,
      chatId TEXT,
      fromUser TEXT,
      toUser TEXT,
      content TEXT,
      payload TEXT,
      metadata JSONB,
      createdAt TIMESTAMPTZ
    );
    CREATE TABLE IF NOT EXISTS reports (
      id TEXT PRIMARY KEY,
      reporterUserId TEXT,
      reportedUserId TEXT,
      reason TEXT,
      evidenceUrls JSONB,
      createdAt TIMESTAMPTZ,
      resolved BOOLEAN DEFAULT FALSE,
      resolution JSONB
    );
    CREATE TABLE IF NOT EXISTS audit (
      id TEXT PRIMARY KEY,
      actor TEXT,
      action TEXT,
      details JSONB,
      timestamp TIMESTAMPTZ
    );
    CREATE UNIQUE INDEX IF NOT EXISTS users_email_unique ON users (email);
    CREATE UNIQUE INDEX IF NOT EXISTS users_phonenumber_unique ON users (phoneNumber) WHERE phoneNumber IS NOT NULL;
    CREATE UNIQUE INDEX IF NOT EXISTS favorites_unique ON favorites (userId, favoriteUserId);
  `)
}

app.get('/api/users', async (req, res) => {
  const result = await pool.query('SELECT * FROM users ORDER BY createdAt DESC')
  res.json(result.rows.map(normalizeUserRow))
})

app.get('/api/users/batch', authenticate, asyncHandler(async (req, res) => {
  const ids = (req.query.ids || '')
    .toString()
    .split(',')
    .map((value) => value.trim())
    .filter(Boolean)

  if (ids.length === 0) {
    return res.status(400).json({ error: 'ids_required', message: 'A comma separated ids query parameter is required' })
  }

  const result = await pool.query('SELECT * FROM users WHERE id = ANY($1)', [ids])
  res.json(result.rows.map(normalizeUserRow))
}))

// Login endpoint - supports email or phone number
app.post('/api/auth/login', asyncHandler(async (req, res) => {
  const body = req.body || {}
  const emailOrPhone = (body.email || body.phoneNumber || '').trim().toLowerCase()
  const password = body.password || ''

  if (!emailOrPhone || !password) {
    return res.status(400).json({ error: 'email_phone_password_required', message: 'Email/phone and password are required' })
  }

  // Check if it's an email or phone
  const isEmail = emailOrPhone.includes('@')

  const userResult = isEmail
    ? await pool.query('SELECT * FROM users WHERE email = $1', [emailOrPhone])
    : await pool.query('SELECT * FROM users WHERE phoneNumber = $1', [emailOrPhone])

  const user = userResult.rows[0]

  if (!user || !user.passwordhash || !(await bcrypt.compare(password, user.passwordhash))) {
    return res.status(401).json({ error: 'invalid_credentials', message: 'Invalid email/phone or password' })
  }

  const token = signToken({ sub: user.id, email: user.email, phone: user.phoneNumber || user.phonenumber, role: user.role || 'user' })
  res.json({ token, user: normalizeUserRow(user) })
}))

// Register endpoint - explicit user registration
app.post('/api/auth/register', asyncHandler(async (req, res) => {
  const body = req.body || {}
  const email = (body.email || '').trim().toLowerCase()
  const phoneNumber = body.phoneNumber ? (body.phoneNumber || '').trim() : null
  const password = body.password || ''
  const displayName = (body.displayName || 'User').trim()

  // Validation
  if (!email && !phoneNumber) {
    return res.status(400).json({ error: 'email_or_phone_required', message: 'Email or phone number is required' })
  }
  if (!password || password.length < 6) {
    return res.status(400).json({ error: 'invalid_password', message: 'Password must be at least 6 characters' })
  }
  if (!displayName) {
    return res.status(400).json({ error: 'displayname_required', message: 'Display name is required' })
  }

  try {
    // Check if email already exists
    if (email) {
      const emailCheck = await pool.query('SELECT id FROM users WHERE email = $1', [email])
      if (emailCheck.rows.length > 0) {
        return res.status(409).json({ error: 'email_exists', message: 'Email already registered' })
      }
    }

    // Check if phone already exists
    if (phoneNumber) {
      const phoneCheck = await pool.query('SELECT id FROM users WHERE phonenumber = $1', [phoneNumber])
      if (phoneCheck.rows.length > 0) {
        return res.status(409).json({ error: 'phone_exists', message: 'Phone number already registered' })
      }
    }

    const id = makeId('u')
    const passwordHash = await bcrypt.hash(password, SALT_ROUNDS)
    const now = new Date().toISOString()
    const gender = body.gender || null
    const bio = body.bio || null

    await pool.query(
      'INSERT INTO users (id, displayName, email, phoneNumber, passwordHash, gender, bio, status, createdAt, role) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10)',
      [id, displayName, email || null, phoneNumber, passwordHash, gender, bio, 'active', now, 'user']
    )

    const user = normalizeUserRow({
      id,
      displayName,
      email: email || null,
      phoneNumber: phoneNumber || null,
      gender: gender || null,
      bio: bio || null,
      status: 'active',
      createdAt: now,
      role: 'user',
      pictureUrls: [],
      interests: [],
      preferredGenders: [],
      preferredGoals: [],
      showDistance: true,
    })

    const token = signToken({ sub: id, email, phoneNumber, role: 'user' })
    res.status(201).json({ token, user })
  } catch (error) {
    console.error('Registration error:', error)
    return res.status(500).json({ error: 'registration_failed', message: 'Failed to create account' })
  }
}))

app.post('/api/users', asyncHandler(async (req, res) => {
  const body = req.body || {}
  const id = body.id || makeId('u')
  const now = new Date().toISOString()
  const user = { id, displayName: body.displayName, email: body.email, phoneNumber: body.phoneNumber, birthdate: body.birthdate, bio: body.bio, gender: body.gender, pictureUrls: body.pictureUrls||[], status: 'active', createdAt: now }
  await pool.query(
    'INSERT INTO users (id, displayName, email, phoneNumber, birthdate, bio, gender, pictureUrls, status, createdAt) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10)',
    [user.id, user.displayName, user.email, user.phoneNumber, user.birthdate, user.bio, user.gender, JSON.stringify(user.pictureUrls), user.status, user.createdAt]
  )
  res.status(201).json(user)
}))

app.get('/api/users/:id', authenticate, asyncHandler(async (req, res) => {
  const result = await pool.query('SELECT * FROM users WHERE id = $1', [req.params.id])
  const user = normalizeUserRow(result.rows[0])
  if (!user) return res.status(404).json({ error: 'not found' })
  res.json(user)
}))

app.put('/api/users/:id', authenticate, asyncHandler(async (req, res) => {
  const body = req.body || {}
  const id = req.params.id
  if (req.user.sub !== id && req.user.role !== 'admin') {
    return res.status(403).json({ error: 'forbidden' })
  }

  const existingResult = await pool.query('SELECT * FROM users WHERE id = $1', [id])
  const existing = normalizeUserRow(existingResult.rows[0])
  const updated = {
    displayName: body.displayName ?? existing?.displayName ?? '',
    email: body.email ?? existing?.email ?? '',
    phoneNumber: body.phoneNumber ?? existing?.phoneNumber ?? null,
    birthdate: body.birthdate ?? existing?.birthdate ?? null,
    bio: body.bio ?? existing?.bio ?? null,
    gender: body.gender ?? existing?.gender ?? null,
    pictureUrls: body.pictureUrls ?? existing?.pictureUrls ?? [],
    latitude: body.latitude ?? existing?.latitude ?? null,
    longitude: body.longitude ?? existing?.longitude ?? null,
    locationName: body.locationName ?? existing?.locationName ?? null,
    interests: body.interests ?? existing?.interests ?? [],
    preferredGenders: body.preferredGenders ?? existing?.preferredGenders ?? [],
    preferredGoals: body.preferredGoals ?? existing?.preferredGoals ?? [],
    maxDistance: body.maxDistance ?? existing?.maxDistance ?? null,
    relationshipGoal: body.relationshipGoal ?? existing?.relationshipGoal ?? null,
    showDistance: body.showDistance ?? existing?.showDistance ?? true,
    status: body.status ?? existing?.status ?? 'active',
  }

  if (!existing) {
    await pool.query(
      'INSERT INTO users (id, displayName, email, phoneNumber, birthdate, bio, gender, pictureUrls, latitude, longitude, locationName, interests, preferredGenders, preferredGoals, maxDistance, relationshipGoal, showDistance, status, createdAt) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,$16,$17,$18,$19)',
      [
        id,
        updated.displayName,
        updated.email,
        updated.phoneNumber,
        updated.birthdate,
        updated.bio,
        updated.gender,
        JSON.stringify(updated.pictureUrls),
        updated.latitude,
        updated.longitude,
        updated.locationName,
        JSON.stringify(updated.interests),
        JSON.stringify(updated.preferredGenders),
        JSON.stringify(updated.preferredGoals),
        updated.maxDistance,
        updated.relationshipGoal,
        updated.showDistance,
        updated.status,
        new Date().toISOString(),
      ]
    )
  } else {
    await pool.query(
      'UPDATE users SET displayName=$1, email=$2, phoneNumber=$3, birthdate=$4, bio=$5, gender=$6, pictureUrls=$7, latitude=$8, longitude=$9, locationName=$10, interests=$11, preferredGenders=$12, preferredGoals=$13, maxDistance=$14, relationshipGoal=$15, showDistance=$16, status=$17 WHERE id=$18',
      [
        updated.displayName,
        updated.email,
        updated.phoneNumber,
        updated.birthdate,
        updated.bio,
        updated.gender,
        JSON.stringify(updated.pictureUrls ?? []),
        updated.latitude,
        updated.longitude,
        updated.locationName,
        JSON.stringify(updated.interests ?? []),
        JSON.stringify(updated.preferredGenders ?? []),
        JSON.stringify(updated.preferredGoals ?? []),
        updated.maxDistance,
        updated.relationshipGoal,
        updated.showDistance,
        updated.status,
        id,
      ]
    )
  }

  await recordAudit(req.user.sub, 'update_user', { userId: id, changes: body })
  const result = await pool.query('SELECT * FROM users WHERE id = $1', [id])
  const user = normalizeUserRow(result.rows[0])
  res.json(user)
}))

// Match discovery and swipe actions
app.get('/api/matches', authenticate, asyncHandler(async (req, res) => {
  const userId = req.query.userId
  const filterGender = req.query.gender
  const filterDistance = parseInt(req.query.maxDistance || '0', 10)
  const onlyFavorites = req.query.favorites === 'true'
  const matchedOnly = req.query.matched === 'true'

  if (!userId) {
    const result = await pool.query('SELECT * FROM users WHERE status = $1', ['active'])
    return res.json(result.rows.map(normalizeUserRow))
  }

  if (matchedOnly) {
    const matches = await pool.query(
      'SELECT userA, userB FROM matches WHERE userA = $1 OR userB = $1',
      [userId]
    )
    const matchedIds = matches.rows
      .map((row) => (row.usera === userId ? row.userb : row.usera))
      .filter(Boolean)

    if (matchedIds.length === 0) {
      return res.json([])
    }

    const result = await pool.query('SELECT * FROM users WHERE id = ANY($1) AND status = $2', [matchedIds, 'active'])
    return res.json(result.rows.map(normalizeUserRow))
  }

  let candidateIds = null
  if (onlyFavorites) {
    const favorites = await pool.query('SELECT favoriteUserId FROM favorites WHERE userId = $1', [userId])
    const ids = favorites.rows.map((row) => row.favoriteuserid)
    if (ids.length === 0) return res.json([])
    candidateIds = ids
  }

  let query = 'SELECT * FROM users WHERE id != $1 AND status = $2'
  const params = [userId, 'active']

  if (candidateIds) {
    query += ' AND id = ANY($3)'
    params.push(candidateIds)
  }

  if (filterGender) {
    query += ' AND gender = $' + (params.length + 1)
    params.push(filterGender)
  }

  if (filterDistance > 0) {
    query += ' AND latitude IS NOT NULL AND longitude IS NOT NULL'
  }

  const result = await pool.query(query, params)
  let rows = result.rows

  if (filterDistance > 0) {
    const current = await pool.query('SELECT latitude, longitude, maxDistance FROM users WHERE id = $1', [userId])
    if (!current.rows[0] || current.rows[0].latitude == null || current.rows[0].longitude == null) {
      return res.json([])
    }
    const { latitude, longitude, maxdistance } = current.rows[0]
    rows = rows.filter((user) => {
      const dist = calculateDistanceKm(latitude, longitude, user.latitude, user.longitude)
      return dist <= (filterDistance > 0 ? filterDistance : maxdistance || 50)
    })
  }

  res.json(rows.map(normalizeUserRow))
}))

app.post('/api/swipes', authenticate, asyncHandler(async (req, res) => {
  const body = req.body || {}
  const id = makeId('s')
  const now = new Date().toISOString()
  const swipe = { id, swiperId: body.swiperId, swipedUserId: body.swipedUserId, action: body.action, createdAt: now }
  await pool.query('INSERT INTO swipes (id, swiperId, swipedUserId, action, createdAt) VALUES ($1,$2,$3,$4,$5)', [swipe.id, swipe.swiperId, swipe.swipedUserId, swipe.action, swipe.createdAt])

  if (swipe.action === 'like') {
    const mutual = await pool.query('SELECT * FROM swipes WHERE swiperId = $1 AND swipedUserId = $2 AND action = $3', [swipe.swipedUserId, swipe.swiperId, 'like'])
    if (mutual.rows.length > 0) {
      const matchId = makeId('m')
      const match = { id: matchId, userA: swipe.swiperId, userB: swipe.swipedUserId, status: 'matched', createdAt: now }
      await pool.query('INSERT INTO matches (id, userA, userB, status, createdAt) VALUES ($1,$2,$3,$4,$5)', [match.id, match.userA, match.userB, match.status, match.createdAt])
      return res.status(201).json({ matched: true, match })
    }
  }

  res.status(201).json({ matched: false, swipe })
}))

app.post('/api/favorites', authenticate, asyncHandler(async (req, res) => {
  const body = req.body || {}
  const id = makeId('f')
  const now = new Date().toISOString()
  const favorite = { id, userId: body.userId, favoriteUserId: body.favoriteUserId, createdAt: now }
  await pool.query('INSERT INTO favorites (id, userId, favoriteUserId, createdAt) VALUES ($1,$2,$3,$4) ON CONFLICT (userId, favoriteUserId) DO NOTHING', [favorite.id, favorite.userId, favorite.favoriteUserId, favorite.createdAt])
  res.status(201).json(favorite)
}))

app.get('/api/favorites/:userId', authenticate, asyncHandler(async (req, res) => {
  const result = await pool.query('SELECT favoriteUserId FROM favorites WHERE userId = $1', [req.params.userId])
  res.json(result.rows.map((row) => row.favoriteuserid))
}))

app.post('/api/users/:id/location', authenticate, asyncHandler(async (req, res) => {
  const body = req.body || {}
  const id = req.params.id
  const latitude = body.latitude
  const longitude = body.longitude
  const locationName = body.locationName || null
  if (latitude == null || longitude == null) {
    return res.status(400).json({ error: 'location_required', message: 'Latitude and longitude are required' })
  }
  await pool.query('UPDATE users SET latitude = $1, longitude = $2, locationName = $3 WHERE id = $4', [latitude, longitude, locationName, id])
  const result = await pool.query('SELECT * FROM users WHERE id = $1', [id])
  res.json(normalizeUserRow(result.rows[0]))
}))

// Chats
app.post('/api/chats', authenticate, asyncHandler(async (req, res) => {
  const body = req.body || {}
  const userId1 = body.userId1
  const userId2 = body.userId2
  if (!userId1 || !userId2) {
    return res.status(400).json({ error: 'user_ids_required', message: 'Two user IDs are required to create a chat' })
  }

  // Return existing chat if already present
  const existing = await pool.query(
    'SELECT * FROM chats WHERE participants @> $1::jsonb AND participants @> $2::jsonb',
    [JSON.stringify([userId1]), JSON.stringify([userId2])]
  )
  if (existing.rows.length > 0) {
    return res.json(existing.rows[0])
  }

  const id = makeId('c')
  const now = new Date().toISOString()
  const chat = { id, participants: [userId1, userId2], createdAt: now }
  await pool.query('INSERT INTO chats (id, participants, createdAt) VALUES ($1,$2,$3)', [chat.id, JSON.stringify(chat.participants), chat.createdAt])
  res.status(201).json(chat)
}))

app.get('/api/chats', authenticate, asyncHandler(async (req, res) => {
  const userId = req.query.userId
  if (!userId) {
    return res.status(400).json({ error: 'user_id_required', message: 'A userId query parameter is required' })
  }
  const result = await pool.query('SELECT * FROM chats WHERE participants @> $1::jsonb ORDER BY createdAt DESC', [JSON.stringify([userId])])
  res.json(result.rows.map((row) => ({
    id: row.id,
    participants: row.participants,
    createdAt: row.createdat ?? row.createdAt,
  })))
}))

app.get('/api/chats/:chatId/messages', authenticate, asyncHandler(async (req, res) => {
  const result = await pool.query('SELECT * FROM messages WHERE chatId = $1 ORDER BY createdAt ASC', [req.params.chatId])
  res.json(result.rows)
}))

app.post('/api/chats/:chatId/messages', authenticate, asyncHandler(async (req, res) => {
  const body = req.body || {}
  const id = makeId('msg')
  const now = new Date().toISOString()
  const payload = body.serializedMessage ?? body.payload ?? body.content
  const msg = {
    id,
    chatId: req.params.chatId,
    fromUser: body.fromUser,
    toUser: body.toUser,
    content: body.content ?? null,
    payload,
    metadata: body.metadata || {},
    createdAt: now,
  }
  await pool.query(
    'INSERT INTO messages (id, chatId, fromUser, toUser, content, payload, metadata, createdAt) VALUES ($1,$2,$3,$4,$5,$6,$7,$8)',
    [msg.id, msg.chatId, msg.fromUser, msg.toUser, msg.content, msg.payload, JSON.stringify(msg.metadata), msg.createdAt]
  )
  res.status(201).json(msg)
}))

// Reports
app.post('/api/reports', authenticate, asyncHandler(async (req, res) => {
  const body = req.body || {}
  const id = makeId('r')
  const now = new Date().toISOString()
  const rep = { id, reporterUserId: body.reporterUserId, reportedUserId: body.reportedUserId, reason: body.reason, evidenceUrls: body.evidenceUrls||[], createdAt: now, resolved: false }
  await pool.query('INSERT INTO reports (id, reporterUserId, reportedUserId, reason, evidenceUrls, createdAt, resolved) VALUES ($1,$2,$3,$4,$5,$6,$7)', [rep.id, rep.reporterUserId, rep.reportedUserId, rep.reason, JSON.stringify(rep.evidenceUrls), rep.createdAt, rep.resolved])
  res.status(201).json(rep)
}))

// Admin endpoints
app.use('/admin', requireAdmin)

app.get('/admin/users', async (req, res) => {
  const result = await pool.query('SELECT id, displayName, email, phoneNumber, status, createdAt FROM users')
  const masked = result.rows.map(u => ({
    id: u.id,
    displayName: u.displayname ?? u.displayName,
    email: u.email ? u.email.replace(/(.{2}).+(@.+)/,'$1***$2') : null,
    phoneNumber: (u.phonenumber ?? u.phoneNumber) ? (u.phonenumber ?? u.phoneNumber).replace(/.(?=.{2}$)/g,'*') : null,
    status: u.status,
    createdAt: u.createdat ?? u.createdAt,
  }))
  res.json(masked)
})

app.get('/admin/users/:id', async (req, res) => {
  const result = await pool.query('SELECT * FROM users WHERE id = $1', [req.params.id])
  const u = result.rows[0]
  if (!u) return res.status(404).json({ error: 'not found' })
  u.pictureUrls = u.pictureurls || u.pictureUrls || []
  res.json(u)
})

app.put('/admin/users/:id', async (req, res) => {
  const body = req.body || {}
  const id = req.params.id
  const existingResult = await pool.query('SELECT * FROM users WHERE id = $1', [id])
  const existing = existingResult.rows[0]
  if (!existing) return res.status(404).json({ error: 'not found' })

  const updated = {
    displayName: body.displayName ?? existing.displayname ?? existing.displayName,
    email: body.email ?? existing.email,
    phoneNumber: body.phoneNumber ?? existing.phonenumber ?? existing.phoneNumber,
    birthdate: body.birthdate ?? existing.birthdate,
    bio: body.bio ?? existing.bio,
    gender: body.gender ?? existing.gender,
    pictureUrls: body.pictureUrls ?? existing.pictureurls ?? existing.pictureUrls ?? [],
    status: body.status ?? existing.status,
  }

  await pool.query(
    'UPDATE users SET displayName=$1, email=$2, phoneNumber=$3, birthdate=$4, bio=$5, gender=$6, pictureUrls=$7, status=$8 WHERE id=$9',
    [updated.displayName, updated.email, updated.phoneNumber, updated.birthdate, updated.bio, updated.gender, JSON.stringify(updated.pictureUrls), updated.status, id]
  )
  await recordAudit('admin', 'update_user', { userId: id, changes: body })
  const result = await pool.query('SELECT * FROM users WHERE id = $1', [id])
  const user = result.rows[0]
  user.pictureUrls = user.pictureurls || user.pictureUrls || []
  res.json(user)
})

app.post('/admin/reports/:id/resolve', async (req, res) => {
  const id = req.params.id
  const body = req.body || {}
  const reportResult = await pool.query('SELECT * FROM reports WHERE id = $1', [id])
  const report = reportResult.rows[0]
  if (!report) return res.status(404).json({ error: 'not found' })

  await pool.query('UPDATE reports SET resolved = TRUE, resolution = $1 WHERE id = $2', [JSON.stringify(body), id])

  if (body.action === 'ban' && report.reporteduserid) {
    await pool.query('UPDATE users SET status = $1 WHERE id = $2', ['banned', report.reporteduserid])
  }

  await recordAudit('admin', 'resolve_report', { reportId: id, action: body.action })
  const updatedResult = await pool.query('SELECT * FROM reports WHERE id = $1', [id])
  res.json(updatedResult.rows[0])
})

app.delete('/admin/chats/:chatId/messages/:messageId', async (req, res) => {
  const chatId = req.params.chatId
  const messageId = req.params.messageId
  const existingResult = await pool.query('SELECT * FROM messages WHERE id = $1 AND chatId = $2', [messageId, chatId])
  const info = existingResult.rows[0]
  if (!info) return res.status(404).json({ error: 'not found' })
  await pool.query('DELETE FROM messages WHERE id = $1 AND chatId = $2', [messageId, chatId])
  await recordAudit('admin', 'delete_message', { chatId, messageId })
  res.json({ deleted: info })
})

app.get('/admin/users/:id/export', async (req, res) => {
  const id = req.params.id
  const userResult = await pool.query('SELECT * FROM users WHERE id = $1', [id])
  const user = userResult.rows[0]
  if (!user) return res.status(404).json({ error: 'not found' })

  const matchesResult = await pool.query('SELECT * FROM matches WHERE userA = $1 OR userB = $1', [id])
  const chatsResult = await pool.query('SELECT * FROM chats WHERE participants @> $1::jsonb', [JSON.stringify([id])])
  const reportsResult = await pool.query('SELECT * FROM reports WHERE reporterUserId = $1 OR reportedUserId = $1', [id])

  await recordAudit('admin', 'export_user', { userId: id })
  res.json({ user, matches: matchesResult.rows, chats: chatsResult.rows, reports: reportsResult.rows })
})

app.get('/admin/audit', async (req, res) => {
  const result = await pool.query('SELECT * FROM audit ORDER BY timestamp DESC')
  res.json(result.rows)
})

app.use((err, req, res, next) => {
  console.error('Unhandled error:', err)
  res.status(500).json({ error: 'internal_server_error' })
})

ensureSchema()
  .then(() => app.listen(PORT, () => console.log(`Express backend listening on http://localhost:${PORT}, DB=${process.env.PGDATABASE || 'fantansia'}`)))
  .catch((err) => {
    console.error('Failed to initialize database schema:', err)
    process.exit(1)
  })

module.exports = app
