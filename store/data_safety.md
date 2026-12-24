# Data safety notes for the app stores

- **Precise location:** used only to confirm a quest check-in, not stored. Asked for "while using the app", at the moment of check-in. Never collected in the background.
- **Photos:** provided by the user for a quest check-in. Private unless the user makes them public and confirms that everyone recognisable agreed. Location data is removed from the photo on the phone before upload.
- **Check-ins made offline** wait in memory until the phone is online, and are lost if the app is closed. The position is never written to the phone.
- **Analytics** may record only the quest id and the result (ok, too far, low accuracy, mocked), never a position.
