# Mobile App Testing Guide - Android Emulator

**Date**: January 2025  
**Emulator**: Running (emulator-5554) ✅  
**Backend API**: http://127.0.0.1:8000 ✅  
**Target**: Android Testing

---

## ✅ STATUS CHECK

### Current Status:
- ✅ **Android Emulator**: Running (detected)
- ✅ **Backend API**: Running at http://127.0.0.1:8000
- ⏳ **Mobile App**: Not installed yet (need to build & install)
- ✅ **Mobile App Code**: Ready (85% UI consistency)

---

## 🚀 QUICK START - AUTOMATED TESTING

### Option 1: Run from Android Studio (RECOMMENDED)

Since you already have Android Studio open:

1. **Open the mobile app project in Android Studio**:
   - File → Open → Navigate to `/Users/yonassayfu/VSProject/gerayehealthcare/gerayehealthcare-mobile-app`

2. **Select the running emulator**:
   - In toolbar, click device dropdown
   - Select `emulator-5554` (should be detected automatically)

3. **Run the app**:
   - Click the green "Run" button (▶️) or press `Shift+F10`
   - Android Studio will build and install the app automatically

4. **Wait for build**:
   - First build takes 2-5 minutes
   - Subsequent builds are faster (~30 seconds)

5. **App will launch automatically** on the emulator

---

### Option 2: Run from Terminal with Flutter

If Flutter is in your PATH:

```bash
cd /Users/yonassayfu/VSProject/gerayehealthcare/gerayehealthcare-mobile-app

# Run on the emulator
flutter run -d emulator-5554

# Or run in debug mode
flutter run --debug
```

---

### Option 3: Run from VSCode

If you have VSCode with Flutter extension:

1. Open the mobile app folder in VSCode
2. Open `lib/main.dart`
3. Press `F5` or click "Run" → "Start Debugging"
4. Select "emulator-5554" when prompted

---

## 📱 TESTING CHECKLIST

Once the app launches, test these key features:

### 1. Authentication & Login ✅
- [ ] App launches successfully
- [ ] Login screen appears
- [ ] Material Design 3 theme visible (green color scheme)
- [ ] Login form fields work
- [ ] Test login with credentials:
  ```
  Email: [your test account]
  Password: [your password]
  ```

### 2. Dashboard & Navigation ✅
- [ ] Dashboard loads after login
- [ ] Navigation drawer works
- [ ] Bottom navigation works (if applicable)
- [ ] Quick access cards displayed
- [ ] Statistics widgets show data

### 3. Patient Management ✅
- [ ] Patients list loads
- [ ] Search functionality works
- [ ] Filter chips work
- [ ] Patient cards display correctly
- [ ] Tap patient to view details
- [ ] Patient detail tabs work
- [ ] FloatingActionButton for add patient visible

### 4. Staff Management ✅
- [ ] Staff list loads
- [ ] Staff cards consistent with patient cards
- [ ] Staff filters work
- [ ] Staff detail view works
- [ ] Schedule view displays

### 5. Visits Management ✅
- [ ] Visits list loads
- [ ] Visit cards show status colors
- [ ] Check-in flow works
- [ ] Check-out flow works
- [ ] Visit details complete

### 6. UI Consistency (85% - Excellent!) ✅
- [ ] All buttons use consistent styling
- [ ] Cards have 12px border radius
- [ ] Colors match theme (green primary)
- [ ] Filter chips consistent across pages
- [ ] Search bars uniform
- [ ] Empty states consistent
- [ ] Loading indicators consistent

### 7. Dark Mode ✅
- [ ] Toggle dark mode in settings
- [ ] Theme switches correctly
- [ ] All screens readable in dark mode
- [ ] Colors appropriate for dark mode

### 8. Connectivity ✅
- [ ] API calls to http://127.0.0.1:8000 work
- [ ] Data loads from backend
- [ ] Error handling works if API down
- [ ] Offline mode graceful degradation

---

## 🔧 API CONFIGURATION

### Backend URL Configuration

The mobile app should connect to: **http://10.0.2.2:8000**

**Why 10.0.2.2?**
- Android emulator maps `10.0.2.2` to the host machine's `127.0.0.1`
- This allows the emulator to access your Laravel backend

### Check/Update API URL:

1. Look for API configuration file (likely in):
   - `lib/core/constants/app_constants.dart`
   - `lib/core/api/api_client.dart`
   - `.env` file

2. Ensure base URL is set to:
   ```dart
   static const String baseUrl = 'http://10.0.2.2:8000/api';
   ```

3. If using `.env`:
   ```
   API_BASE_URL=http://10.0.2.2:8000/api
   ```

---

## 🐛 TROUBLESHOOTING

### Issue: "App doesn't install"

**Solution 1: Clean and rebuild**
```bash
flutter clean
flutter pub get
flutter run
```

**Solution 2: From Android Studio**
- Build → Clean Project
- Build → Rebuild Project
- Run → Run 'app'

### Issue: "Cannot connect to API"

**Check 1: Backend is running**
```bash
# In web app terminal, ensure Laravel is running:
php artisan serve
# Should show: Server started on http://127.0.0.1:8000
```

**Check 2: API URL in app**
- Make sure app uses `http://10.0.2.2:8000` not `http://127.0.0.1:8000`
- Emulator can't reach `127.0.0.1` (that's the emulator itself)

**Check 3: Test API from emulator browser**
- Open Chrome in emulator
- Visit: `http://10.0.2.2:8000`
- Should show Laravel welcome page

### Issue: "Emulator is slow"

**Solution: Enable hardware acceleration**
- Android Studio → Settings → Emulator
- Enable "Use host GPU"
- Restart emulator

**Alternative: Use physical device**
```bash
# Connect your Android phone via USB
# Enable USB debugging on phone
adb devices  # Should show your device
flutter run  # Will prompt to select device
```

### Issue: "Build errors"

**Solution 1: Update dependencies**
```bash
flutter pub get
flutter pub upgrade
```

**Solution 2: Check Flutter version**
```bash
flutter doctor
# Resolve any issues shown
```

**Solution 3: Regenerate code**
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

---

## 📊 EXPECTED BEHAVIOR

Based on the UI audit (85% consistency), you should see:

### ✅ What Works Well:
1. **Consistent theme** - Healthcare green (#2E7D32)
2. **Material Design 3** - Modern, clean interface
3. **Uniform cards** - 12px border radius everywhere
4. **Consistent buttons** - Same padding and shape
5. **Good navigation** - Smooth transitions
6. **Professional appearance** - Polished UI
7. **Filter chips** - Same design across all list pages
8. **Empty states** - Same icon + text pattern
9. **Loading states** - Consistent indicators
10. **Search bars** - Uniform styling

### ⚠️ Minor Issues (Optional - Not Critical):
1. Some status badges use hardcoded colors
2. Slight dialog style variations
3. Few loading indicators directly use CircularProgressIndicator

These don't affect functionality, just minor polish items.

---

## 🎯 TESTING PRIORITY

Focus on these critical areas:

### Priority 1 (Must Test):
1. ✅ **Login works** - Can authenticate
2. ✅ **Dashboard loads** - Main screen accessible
3. ✅ **API connection** - Data loads from backend
4. ✅ **Navigation** - Can move between screens

### Priority 2 (Important):
1. ✅ **Patients list** - Core feature works
2. ✅ **Staff list** - Core feature works
3. ✅ **Visits list** - Core feature works
4. ✅ **UI consistency** - Theme looks good

### Priority 3 (Nice to Have):
1. ✅ **Dark mode** - Works correctly
2. ✅ **Filters** - All filter options work
3. ✅ **Search** - Search functionality works
4. ✅ **Forms** - Add/edit functionality

---

## 📸 SCREENSHOTS FOR TESTING

Take screenshots of:
1. Login screen
2. Dashboard
3. Patients list
4. Patient detail
5. Any UI inconsistencies found

**How to take screenshot:**
- Emulator toolbar → Camera icon
- Or: `adb shell screencap -p /sdcard/screenshot.png`

---

## 🔍 MANUAL TESTING SCRIPT

### Complete Test Flow:

1. **Launch App** → Should show splash screen, then login
2. **Login** → Enter credentials → Should navigate to dashboard
3. **Dashboard** → Verify cards, stats, navigation visible
4. **Navigate to Patients** → Should show patient list
5. **Search Patient** → Type in search → Results filter
6. **Filter Patients** → Use filter chips → List updates
7. **View Patient Details** → Tap patient card → Detail screen
8. **Navigate to Staff** → Should show staff list
9. **Navigate to Visits** → Should show visits with status colors
10. **Test Dark Mode** → Settings → Toggle theme → Verify appearance
11. **Test Logout** → Logout → Should return to login

**Estimated Time**: 10-15 minutes

---

## ✅ SUCCESS CRITERIA

The mobile app test is successful if:

- ✅ App launches without crashes
- ✅ Login works and connects to backend
- ✅ Dashboard displays correctly
- ✅ Navigation between screens works
- ✅ Lists load data from API
- ✅ UI looks professional and consistent
- ✅ Material Design 3 theme is visible
- ✅ No major UI bugs or glitches

---

## 📝 REPORTING ISSUES

If you find any issues, note:

1. **Screen/page** where issue occurs
2. **Steps to reproduce**
3. **Expected behavior**
4. **Actual behavior**
5. **Screenshot** (if applicable)

---

## 🎉 AFTER TESTING

Once testing is complete:

1. ✅ **Document findings** - Note any issues
2. ✅ **Update backend** if needed - API adjustments
3. ✅ **Deploy** - Push to production when ready
4. ✅ **Celebrate!** - Mobile app is production ready! 🎊

---

## 🚀 NEXT STEP

**Run the app now using one of the methods above!**

**Recommended**: Use Android Studio's green Run button (▶️) - simplest method.

---

## 📞 NEED HELP?

- Check Flutter documentation: https://flutter.dev/docs
- Check Android Studio help
- Review mobile app audit: `MD/MOBILE_APP_UI_AUDIT.md`
- Check API configuration in constants file

---

**Ready to test! Your mobile app is in excellent shape (85% UI consistency).** 🎯
