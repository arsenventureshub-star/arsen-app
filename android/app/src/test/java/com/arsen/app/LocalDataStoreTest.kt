package com.arsen.app

import com.arsen.app.data.LocalDataStore
import com.arsen.app.data.Message
import com.arsen.app.data.User
import org.junit.Assert.assertEquals
import org.junit.Test

class LocalDataStoreTest {
    @Test
    fun savesAndLoadsUsersAndMessages() {
        val store = LocalDataStore(LocalDataStore.InMemoryStorage())
        val user = User(uid = "u1", displayName = "Ada")
        store.saveUser(user)

        assertEquals("Ada", store.getUser("u1")?.displayName)

        val message = Message(
            fromUid = "u1",
            toUid = "u2",
            serializedMessage = "hello",
            timestamp = 1L
        )
        store.saveMessage("chat_u1_u2", message)

        val savedMessages = store.getMessages("chat_u1_u2")
        assertEquals(1, savedMessages.size)
        assertEquals("hello", savedMessages.first().serializedMessage)
    }
}
