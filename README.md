# @getcello/cello-react-native

> React Native wrapper to bridge our iOS and Android SDK

### 🏠 [Website](https://www.cello.so/)

### 📚 [Developer Docs](https://docs.cello.so/docs/cello-for-react-native)

---

- 📂 [Homepage](https://github.com/getcello/cello-react-native#readme)
  - [Installation](#installation)
    - [Android](#android)
      - [Android: Automatic linking with React Native v0.59 and below](#android-automatic-linking-with-react-native-v059-and-below)
      - [Android: Manual linking with React Native v0.59 and below](#android-manual-linking-with-react-native-v059-and-below)
      - [Android: Setup](#android-setup)
      - [Android: Permissions](#android-permissions)
    - [IOS](#ios)
      - [iOS: Manual linking with React Native v0.59 and below](#ios-manual-linking-with-react-native-v059-and-below)
      - [iOS: Setup](#ios-setup)
    - [Expo](#expo)
  - [Common Methods](#methods)
  - [Usage](#usage)
  - [Troubleshooting](#troubleshooting)
  - [Author](#author)
  - [Show your support](#show-your-support)
  - [License](#-license)

---

## Installation

```sh
npm install @getcello/cello-react-native
```

or

```sh
yarn add @getcello/cello-react-native
```

---

### Android

If you're using React Native v0.60 or above, the library will be linked automatically without any steps being taken.

#### Android: Automatic linking with React Native v0.59 and below

```sh
react-native link @getcello/cello-react-native
```

#### Android: Manual linking with React Native v0.59 and below

- Add below code to `android/settings.gradle`

```Gradle
include ':cello-react-native'
project(':cello-react-native').projectDir = new File(rootProject.projectDir, '../node_modules/@getcello/cello-react-native/android')
```

- Then edit `android/app/build.gradle`, inside `dependencies` at very bottom add

```Gradle
implementation project(':cello-react-native')
```

#### Android: Setup

- Add below lines to `android/app/src/main/java/com/YOUR_APP/app/MainApplication.java` inside `onCreate` method, replacing `productId` and `token` which can be found in your [settings page](https://portal.cello.so/).

```java
import com.celloreactnative.CelloReactNativeModule; //  <-- Add this line

// ...

@Override
public void onCreate() {
  super.onCreate();
  SoLoader.init(this, /* native exopackage */ false);

  // ...

  CelloReactNativeModule.initialize("productId", "token"); // <-- Add this line

  // ...
}
```

- Open `android/build.gradle` and change `minSdkVersion` to **21**, `compileSdkVersion` to at least **34** and `targetSdkVersion` to at least **34**

```Gradle
buildscript {
    // ...
    ext {
        buildToolsVersion = "29.0.2"
        minSdkVersion = 21 // <-- Here
        compileSdkVersion = 34 // <-- Here
        targetSdkVersion = 34 // <-- Here
    }
    // ...
}
```

- In `android/build.gradle` make sure that `com.android.tools.build:gradle` version is greater than `8.1.1`

```Gradle
dependencies {
    classpath("com.android.tools.build:gradle:8.1.1")
    // ...
}
```

#### Android: Permissions

You will need to include the [INTERNET](http://developer.android.com/reference/android/Manifest.permission.html#INTERNET) permission in `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

---

### IOS

Cello for iOS requires a **minimum iOS version of 15.**

```sh
cd ios
pod install
cd ..
```

If you're using React Native v0.60 or above, the library will be linked automatically without any steps being taken.

The iOS SDK (`CelloSDK.xcframework`) ships inside this package, so there is nothing to add to your `Podfile`. Don't also add `CelloSDK` through the `Podfile` or Swift Package Manager: the app would get two copies of the framework. With a `pod 'CelloSDK'` line, `pod install` stops with `target has frameworks with conflicting names: cellosdk.xcframework`; remove that line.

#### iOS: Setup

- Open `ios/AppDelegate.m` then add below code:

- At the top of file add the following:

```Objective-C
#import "AppDelegate.h"
#import <React/RCTBridge.h>
#import <React/RCTBundleURLProvider.h>
#import <React/RCTRootView.h>
// ...
#import <CelloReactNative.h> // <-- Add This
```

- Inside `didFinishLaunchingWithOptions` before `return YES` add, remember to replace `productId` and `token` which can be found in your [Cello Portal](https://portal.cello.so/):

```Objective-C
  // ...
  self.window.rootViewController = rootViewController;

  [CelloReactNative initialize:for@"productId" with:@"token"]; // <-- Add this (Remember to replace strings with your product id and token)

  return YES;
  }
```

---

### Expo

If you are using Expo, you can use the built-in plugin.

After installing this package, add the [config plugin](https://docs.expo.io/guides/config-plugins/) to the [`plugins`](https://docs.expo.io/versions/latest/config/app/#plugins) array of your `app.json` or `app.config.js`:

```json
{
  "expo": {
    "plugins": ["@getcello/cello-react-native"]
  }
}
```

The plugin provides props to set environment. Every time you change the props or plugins, you'll need to rebuild (and `prebuild`) the native app. If no extra properties are added, defaults will be used.

- `env` (_string_): Set to your desired environment, such as `prod`, `sandbox`. Optional. Defaults to `prod`.

```json
{
  "expo": {
    "plugins": [
      [
        "@getcello/cello-react-native",
        {
          "env": "sandbox"
        }
      ]
    ]
  }
}
```

Next, rebuild your app as described in the ["Adding custom native code"](https://docs.expo.io/workflow/customizing/) guide.

- `linkHosts` (_string[]_): extra hosts the SDK treats as Cello referral links, for example a custom link domain. Optional; `<shortname>.cello.so` links work without it. Sets `CelloLinkHosts` on iOS and the `cello_link_hosts` resource on Android.

## Referral links

A Cello referral link (`https://<shortname>.cello.so/<code>`) can open your app directly and hand the SDK the referral code.

1. Claim the link domain. With Expo, in `app.json`:

   ```json
   {
     "expo": {
       "ios": { "associatedDomains": ["applinks:<shortname>.cello.so"] },
       "android": {
         "intentFilters": [
           {
             "action": "VIEW",
             "autoVerify": true,
             "data": [{ "scheme": "https", "host": "<shortname>.cello.so" }],
             "category": ["BROWSABLE", "DEFAULT"]
           }
         ]
       }
     }
   }
   ```

   Without Expo, add `applinks:<shortname>.cello.so` under Signing & Capabilities > Associated Domains in Xcode, and an `android:autoVerify="true"` intent filter for `https://<shortname>.cello.so` to your main activity.

2. Give the SDK your product ID when the app starts, once, outside any component (for example at the top of `index.js` or `app/_layout.tsx`). It's the same product ID you pass to `Cello.initialize`. Links arrive before anyone signs in, so the SDK needs it before `initialize`; a link that comes in first waits for it.

   ```ts
   Cello.configure('your-product-id');
   ```

3. Forward incoming links to the SDK. `handleUrl` resolves `true` only for Cello links, so pass anything else to your own routing. With Expo Router, in `app/+native-intent.tsx`:

   ```ts
   import Cello from '@getcello/cello-react-native';

   export async function redirectSystemPath({ path }: { path: string; initial: boolean }) {
     return (await Cello.handleUrl(path)) ? '/' : path;
   }
   ```

   Without Expo Router, call `Cello.handleUrl(url)` from `Linking.getInitialURL()` and `Linking.addEventListener('url', ...)`.

4. Read the referral. It arrives as the `CelloEvents.referralReceived` event and stays available from `Cello.getPendingReferral()` until `Cello.initialize` sends it with the new user's first boot.

   ```ts
   Cello.getPendingReferral().then(setReferral);
   const subscription = Cello.addListener(CelloEvents.referralReceived, setReferral);
   ```

   A referral has `code`, `destination`, `campaignId`, `referrerFirstName`, `url`, `source` (`appLink`, `installReferrer`, `universalLink`, `pasteboard` or `code`), `isDeferred` and `receivedAt`.

5. After a Google Play install, the landing page has put the link in the install referrer. On first launch, call `Cello.checkInstallReferrer()`; the referral then arrives like a tapped link. It resolves `false` on iOS.

   After an App Store install, the landing page copies the link before sending people to the store. On first launch, call `Cello.checkPasteboardForReferral()`; when it resolves `true`, show `<CelloPasteButton style={{ width: 160, height: 48 }} />`. One tap gives the SDK the link without iOS's paste alert (iOS 16 and later). `Cello.readPasteboardForReferral()` reads it directly and shows the alert instead.

6. If someone types a code, call `Cello.setReferralCode(code)`.

---

## Methods

## Import

### `import Cello from '@getcello/cello-react-native';`

---

### `Cello.initialize()`

Initializes the Cello Referral Component in your product

### API Styles

The `initialize` method supports two calling styles:

#### 1. Object-based API (Recommended - New)

```javascript
import Cello from '@getcello/cello-react-native';

const config = await Cello.initialize({
  productId: 'your-product-id',
  token: 'your-token',
  productUserDetails: {
    firstName: 'John',
    lastName: 'Doe',
    fullName: 'John Doe',
    email: 'john.doe@example.com',
  },
});
```

#### 2. Argument-based API (Legacy - Still Supported)

```javascript
const config = await Cello.initialize('your-product-id', 'your-token');
```

### InitializeOptions

| Property           | Type               | Required | Description                       |
| ------------------ | ------------------ | -------- | --------------------------------- |
| productId          | string             | yes      | Your product ID from Cello Portal |
| token              | string             | yes      | User authentication token         |
| productUserDetails | ProductUserDetails | no       | User details object (see below)   |

### ProductUserDetails

Optional object with user information:

| Property  | Type   | Description          |
| --------- | ------ | -------------------- |
| firstName | string | User's first name    |
| lastName  | string | User's last name     |
| fullName  | string | User's full name     |
| email     | string | User's email address |

### Returns

`Promise<configuration>`

---

### `Cello.showFab()`

Shows the Floating action button or bookmark that launches the Referral Component

---

### `Cello.hideFab()`

Hides the Floating action button or bookmark that launches the Referral Component

---

### `Cello.openWidget()`

Opens Referral Component

---

### `Cello.hideWidget()`

Closes Referral Component

---

### `Cello.shutdown()`

Closes Referral Component

---

### `Cello.getActiveUcc()`

A method to get an active ucc and invite link for the currently logged in user.

### Returns

`{ ucc, link }`

---

### `Cello.getCampaignConfig()`

A method to get the campaign configuration for your product.

### Returns

`Promise<campaignConfig | null>`

Returns a campaign config object with the following properties:

- `primaryCurrency` (string): Primary currency code
- `revenuePercentage` (number): Percentage of attributed new revenue that will be paid as a reward
- `rewardCap` (number): Maximum reward that can be earned per referral
- `newSignupBonus` (number): Additional reward for signups to encourage more sharing
- `newPurchaseBonus` (number): Additional reward for purchases to encourage more sharing
- `newUserDiscountMonth` (number): How long new users get a discount
- `newUserDiscountPercentage` (number): The discount new users get

Returns `null` if the SDK is not initialized or if campaign config is not available.

---

### `Cello.updateToken(token)`

Updates the token and also verifies it.

### Options

| Type  | Type   | Required |
| ----- | ------ | -------- |
| token | string | yes      |

### Returns

`Promise<configuration>`

---

### `Cello.changeLanguage(language)`

A method to change the language of the Referral component at runtime without re-initialising it.

### Options

| Type     | Type   | Required |
| -------- | ------ | -------- |
| language | string | yes      |

---

## Usage

[Check example app](https://github.com/getcello/cello-react-native/blob/main/example/src/App.tsx)

---

## Troubleshooting

- #### This project uses AndroidX dependencies, but the 'android.useAndroidX' property is not enabled.

  - To enable `jetifier`, add those two lines to your `gradle.properties` file:
    ```
    android.useAndroidX=true
    android.enableJetifier=true
    ```

- #### When Android app keeps stopping (E/AndroidRuntime: FATAL EXCEPTION: mqt_native_modules)

  - Add those lines to `dependencies` in `./android/app/build.gradle`:
    ```
    implementation 'androidx.appcompat:appcompat:1.6.1'
    ```

- #### When tests with Jest fail mentioning "Cannot read property 'TOKEN_ABOUT_TO_EXPIRE' of undefined"
  - Make a `jest.mock` function with the library:
    ```
    // jest/setup.ts
    jest.mock('@getcello/cello-react-native', () => jest.fn());
    ```

---

## Author

👤 **Cello (https://www.cello.so/)**

## Show your support

Give a ⭐️ if this project helped you!

## 📝 License

This project is [MIT](LICENSE) licensed.

---

Created with ❤️ by [Cello](https://cello.so/)
