# CreateHub user profiles

New registrations create a Firebase Authentication account and a Cloud Firestore
document at `users/{uid}`. The document stores `uid`, `email`, `fullName`,
`role`, and `createdAt`. Artist-seller profiles also store `shopName`,
`phoneNumber`, and `bio`. Passwords are handled only by Firebase Authentication
and are never written to Firestore.

## Firebase setup

1. In the Firebase console for `createhub-12dcc`, create a Cloud Firestore
   database if one does not already exist.
2. Deploy the checked-in `firestore.rules` using the Firebase CLI from the
   project root (`firebase deploy --only firestore:rules`), or publish the same
   rules in the Firestore Rules tab.
3. Keep Email/Password enabled in Firebase Authentication.

The rules let a signed-in user create and read only the profile document whose
ID matches their Firebase Auth UID. They reject profile writes from other
accounts and prevent client-side profile edits until an edit flow is added.

## Profile fields

| Field | Value |
| --- | --- |
| `uid` | Firebase Authentication UID |
| `email` | Account email |
| `fullName` | Name entered during registration |
| `role` | `buyer` or `artist_seller` |
| `createdAt` | Firestore server timestamp |
| `shopName`, `phoneNumber`, `bio` | Seller-only fields |
