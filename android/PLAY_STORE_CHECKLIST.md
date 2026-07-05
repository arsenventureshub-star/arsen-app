# Fantansia Play Store Release Checklist

1. Age verification
   - Ensure all users are 18+.
   - Use phone verification and clear terms of service.

2. Content policy compliance
   - Do not allow explicit minors or harmful content.
   - Clearly label the app as social/hookup with appropriate warnings.

3. Privacy and permissions
   - Request only required permissions (Internet, location if used).
   - Display a privacy policy and explain private messaging.

4. Moderation and reporting
   - Add in-app reporting and blocking.
   - Persist reports to your backend and review via admin tools.

5. Security
   - Use a secure backend for user identity and session tokens.
   - Use Signal protocol for end-to-end encrypted messaging.
   - Secure keys with Android Keystore.

6. Backend rules
   - Restrict writes and reads to authenticated users on the server.
   - Prevent clients from modifying other users' signal prekeys.

7. App store metadata
   - Provide accurate app category, description, and age rating.
   - Include privacy policy URL and support contact.
