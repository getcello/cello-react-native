import CelloSDK

@objc(CelloReactNative)
class CelloReactNative: NSObject {

  @objc(initialize:withToken:withEnvironment:withProductUserDetails:withLanguage:withThemeMode:withResolver:withRejecter:)
  func initialize(productId: String, token: String, environment: String?, productUserDetailsDict: NSDictionary?, language: String?, themeMode: String?, resolve: @escaping RCTPromiseResolveBlock, reject: @escaping RCTPromiseRejectBlock) -> Void {
    let resolver = resolve
    let rejecter = reject

    let productUserDetails: ProductUserDetails?
    if let dict = productUserDetailsDict, dict.count > 0 {
      productUserDetails = ProductUserDetails(
        firstName: dict["firstName"] as? String,
        lastName: dict["lastName"] as? String,
        fullName: dict["fullName"] as? String,
        email: dict["email"] as? String
      )
    } else {
      productUserDetails = nil
    }

    Cello.initialize(for: productId, with: token, environment: environment, productUserDetails: productUserDetails, language: language, themeMode: themeMode) { result in
      switch result {
        case .success(let configuration):
          resolver(configuration)
        case .failure(let error):
          rejecter("InitializationError", "Failed to initialize Cello: \(error.localizedDescription)", error)
      }
    }
  }

  @objc(updateToken:withResolver:withRejecter:)
  func updateToken(token: String, resolve: @escaping RCTPromiseResolveBlock, reject: @escaping RCTPromiseRejectBlock) {
    if #available(iOS 14.0, *) {
      Cello.updateToken(token: token) { result in
        switch result {
          case .success(let res):
            resolve(res)
          case .failure(let error):
            reject("TokenUpdateError", "Failed to update token: \(error.localizedDescription)", error)
        }
      }
    } else {
      reject("UnavailableError", "Token update feature is not available in your iOS version.", nil)
    }
  }

  @objc(changeLanguage:withResolver:withRejecter:)
  func changeLanguage(language: String, resolve: @escaping RCTPromiseResolveBlock, reject: @escaping RCTPromiseRejectBlock) {
    if #available(iOS 14.0, *) {
      Cello.changeLanguage(to: language) { result in
        switch result {
          case .success(let res):
            resolve(res)
          case .failure(let error):
            reject("LanguageChangeError", "Failed to change language: \(error.localizedDescription)", error)
        }
      }
    } else {
      reject("UnavailableError", "Language change feature is not available in your iOS version.", nil)
    }
  }

  @objc(setThemeMode:withResolver:withRejecter:)
  func setThemeMode(themeMode: String, resolve: @escaping RCTPromiseResolveBlock, reject: @escaping RCTPromiseRejectBlock) {
    if #available(iOS 14.0, *) {
      Cello.setThemeMode(to: themeMode) { result in
        switch result {
          case .success(let res):
            resolve(res)
          case .failure(let error):
            reject("ThemeModeChangeError", "Failed to set theme mode: \(error.localizedDescription)", error)
        }
      }
    } else {
      reject("UnavailableError", "Theme mode change feature is not available in your iOS version.", nil)
    }
  }

  @objc(showFab)
  func showFab() -> Void {
    Cello.showFab()
  }

  @objc(hideFab)
  func hideFab() -> Void {
    Cello.hideFab()
  }

  @objc(openWidget:)
  func openWidget(destination: String?) -> Void {
    Cello.openWidget(destination: destination)
  }

  @objc(hideWidget)
  func hideWidget() -> Void {
    Cello.hideWidget()
  }

  @objc(shutdown)
  func shutdown() -> Void {
    Cello.shutdown()
  }

  @objc(getActiveUcc:withRejecter:)
  func getActiveUcc(_ resolve: @escaping RCTPromiseResolveBlock, reject: @escaping RCTPromiseRejectBlock) -> Void {
    if let result = Cello.getActiveUcc() {
      resolve(result)
    } else {
      reject("NO_ACTIVE_UCC", "No active UCC found", nil)
    }
  }

  @objc(getCampaignConfig:withRejecter:)
  func getCampaignConfig(_ resolve: @escaping RCTPromiseResolveBlock, reject: @escaping RCTPromiseRejectBlock) -> Void {
    if let result = Cello.getCampaignConfig() {
      resolve(result)
    } else {
      resolve(nil)
    }
  }

  @objc(getConfiguration:withRejecter:)
  func getConfiguration(_ resolve: @escaping RCTPromiseResolveBlock, reject: @escaping RCTPromiseRejectBlock) -> Void {
    if let configuration = Cello.getConfiguration() {
      resolve(configuration.asDictionary())
    } else {
      resolve(nil)
    }
  }

  @objc(configure:)
  func configure(productId: String) {
    Cello.configure(productId: productId)
  }

  @objc(handleUrl:withResolver:withRejecter:)
  func handleUrl(url: String, resolve: @escaping RCTPromiseResolveBlock, reject: @escaping RCTPromiseRejectBlock) {
    guard let parsed = URL(string: url) else {
      resolve(false)
      return
    }
    resolve(Cello.handle(url: parsed))
  }

  @objc(getPendingReferral:withRejecter:)
  func getPendingReferral(_ resolve: @escaping RCTPromiseResolveBlock, reject: @escaping RCTPromiseRejectBlock) {
    resolve(Cello.pendingReferral.map(CelloReferralBridge.dictionary))
  }

  @objc(setReferralCode:withResolver:withRejecter:)
  func setReferralCode(code: String, resolve: @escaping RCTPromiseResolveBlock, reject: @escaping RCTPromiseRejectBlock) {
    resolve(Cello.setReferralCode(code))
  }

  @objc(clearPendingReferral)
  func clearPendingReferral() {
    Cello.clearPendingReferral()
  }

  @objc(checkPasteboardForReferral:withRejecter:)
  func checkPasteboardForReferral(_ resolve: @escaping RCTPromiseResolveBlock, reject: @escaping RCTPromiseRejectBlock) {
    if #available(iOS 14.0, *) {
      Cello.checkPasteboardForReferral { hasURL in
        resolve(hasURL)
      }
    } else {
      resolve(false)
    }
  }

  @objc(checkInstallReferrer:withRejecter:)
  func checkInstallReferrer(_ resolve: @escaping RCTPromiseResolveBlock, reject: @escaping RCTPromiseRejectBlock) {
    resolve(false)
  }

  @objc(readPasteboardForReferral:withRejecter:)
  func readPasteboardForReferral(_ resolve: @escaping RCTPromiseResolveBlock, reject: @escaping RCTPromiseRejectBlock) {
    Cello.readPasteboardForReferral { handled in
      resolve(handled)
    }
  }
}

enum CelloReferralBridge {
  static func dictionary(_ referral: CelloReferral) -> [String: Any] {
    var dictionary: [String: Any] = [
      "code": referral.code,
      "source": referral.source.rawValue,
      "isDeferred": referral.isDeferred,
      "receivedAt": referral.receivedAt.timeIntervalSince1970 * 1000,
    ]
    dictionary["destination"] = referral.destination
    dictionary["campaignId"] = referral.campaignId
    dictionary["referrerFirstName"] = referral.referrerFirstName
    dictionary["url"] = referral.url?.absoluteString
    return dictionary
  }
}
