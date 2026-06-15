# 🔧 How to Fix Android Google Sign-In

## ❌ Error You're Seeing
```
[firebase_auth/invalid-credential] access_token audience is not for this project
```

This error occurs because the SHA-1 fingerprint is not properly configured in Firebase Console.

---

## ✅ Complete Fix (Step-by-Step)

### **Step 1: Get Your SHA-1 Fingerprint**

#### **Method A: Using Android Studio (RECOMMENDED)**
1. Open **Android Studio**
2. Open your project: `C:\Users\DINESH\AndroidStudioProjects\mini project`
3. Click on **Gradle** panel on the right side (elephant icon)
4. Navigate to: **mini project** → **Tasks** → **android** → **signingReport**
5. Double-click **signingReport**
6. In the Run window, look for output like this:
   ```
   Variant: debug
   Config: debug
   Store: C:\Users\DINESH\.android\debug.keystore
   Alias: AndroidDebugKey
   MD5: XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX
   SHA1: AA:BB:CC:DD:EE:FF:00:11:22:33:44:55:66:77:88:99:AA:BB:CC:DD
   SHA-256: ...
   Valid until: ...
   ```
7. **Copy the SHA1 value** (the long hex string with colons)

#### **Method B: Manual keytool command**
If you have Java configured, run:
```bash
keytool -list -v -keystore "%USERPROFILE%\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android
```

---

### **Step 2: Add SHA-1 to Firebase Console**

1. **Open Firebase Console**: https://console.firebase.google.com/
2. **Select your project**: `stdreport`
3. Click the **⚙️ (gear icon)** next to "Project Overview"
4. Click **Project settings**
5. Scroll down to **"Your apps"** section
6. Find your Android app: `com.kec.studentissuereporter`
   - If it doesn't exist, click **"Add app"** → **Android** and add it
7. Click on the Android app to expand it
8. Scroll to **"SHA certificate fingerprints"**
9. Click **"Add fingerprint"**
10. **Paste your SHA-1** from Step 1
11. Click **Save**

---

### **Step 3: Download Fresh google-services.json**

1. Still in Firebase Console (from Step 2)
2. Scroll down in your Android app settings
3. Click **"Download google-services.json"**
4. Replace the file at: `android/app/google-services.json`
5. **Important**: Make sure the file contains your OAuth client with proper SHA-1

The file should look like this:
```json
{
  "project_info": {
    "project_number": "178440686191",
    "project_id": "stdreport"
  },
  "client": [
    {
      "client_info": {
        "mobilesdk_app_id": "1:178440686191:android:0b0e73bb197d48e3371b9a",
        "android_client_info": {
          "package_name": "com.kec.studentissuereporter"
        }
      },
      "oauth_client": [
        {
          "client_id": "178440686191-XXXXXXXXXXXXXXXXXXXXXXXX.apps.googleusercontent.com",
          "client_type": 1,
          "android_info": {
            "package_name": "com.kec.studentissuereporter",
            "certificate_hash": "aabbccddeeff00112233445566778899aabbccdd"
          }
        }
      ],
      "api_key": [
        {
          "current_key": "AIzaSyBF2RBqyCUdIPuKEsWADp8gEZUUaSKcTC4"
        }
      ]
    }
  ]
}
```

**Key things to verify:**
- ✅ `certificate_hash` has your actual SHA-1 (not "sha1" placeholder)
- ✅ `package_name` is `com.kec.studentissuereporter`
- ✅ `oauth_client` array is NOT empty

---

### **Step 4: Enable Google Sign-In in Firebase**

1. In Firebase Console, go to **Authentication**
2. Click **"Sign-in method"** tab
3. Find **Google** in the list
4. Click **Edit** (pencil icon)
5. **Enable** the toggle
6. Add support email if required
7. Click **Save**

---

### **Step 5: Rebuild Your App**

```bash
flutter clean
flutter pub get
flutter build apk --debug
```

Then install the new APK on your phone and test Google Sign-In!

---

## 🎯 Current Status

### ✅ Working Now:
- Email/Password authentication
- Google Sign-In on **Web** (Chrome)

### ⏳ Needs Configuration:
- Google Sign-In on **Android** (needs SHA-1 from steps above)

### 📱 Temporary Behavior:
Until you complete the SHA-1 setup, clicking "Continue with Google" on Android will show:
> "Google Sign-In needs SHA-1 configuration. Please use Email/Password login or configure SHA-1 in Firebase Console."

---

## 🔍 Troubleshooting

### Problem: Can't find signingReport in Android Studio
**Solution**: 
1. Make sure Gradle sync is complete
2. Refresh Gradle: File → Sync Project with Gradle Files
3. Try View → Tool Windows → Gradle

### Problem: keytool command not found
**Solution**: Use Android Studio method instead (Method A above)

### Problem: Still getting invalid-credential error
**Solution**: 
1. Make sure you downloaded the NEW google-services.json AFTER adding SHA-1
2. Run `flutter clean` and rebuild
3. Uninstall the old app from your phone before installing the new one
4. Check that SHA-1 in Firebase matches your debug.keystore SHA-1

---

## 📞 Need Help?

If you're still stuck:
1. Share the SHA-1 fingerprint you found
2. Confirm you've added it to Firebase Console
3. Share the contents of `android/app/google-services.json` (the oauth_client section)

---

## 🚀 Once Configured

After completing all steps, Google Sign-In will work on:
- ✅ Web (Chrome, Firefox, etc.)
- ✅ Android (phone/tablet)
- ✅ iOS (with additional Apple-specific setup)

**Current APK**: `build\app\outputs\flutter-apk\app-debug.apk` 
(Install this on your phone to test)

