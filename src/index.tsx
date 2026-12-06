import * as React from 'react';
import {
  NativeEventEmitter,
  NativeModules,
  Platform,
  requireNativeComponent,
} from 'react-native';
import type { ViewProps } from 'react-native';

export interface ProductUserDetails {
  firstName?: string;
  lastName?: string;
  fullName?: string;
  email?: string;
}

export interface InitializeOptions {
  productId: string;
  token: string;
  environment?: string;
  productUserDetails?: ProductUserDetails;
  language?: string;
  themeMode?: string;
}

export interface CelloConfiguration {
  productId?: string;
  referrerId?: string;
  campaignId?: string;
  ucc?: string;
  shareLink?: string;
  productName?: string;
  language?: string;
  supportedLanguages: string[];
  themeMode?: string;
  platform: string;
  sdkVersion: string;
  tokenTTL: number;
  totalEarnedRewards?: string;
  views: number;
  unreadViewsCount: number;
  hasPaymentDetails: boolean;
  onboardingShown: boolean;
  isUserBlocked: boolean;
  isWidgetUnavailable: boolean;
  showFullWidget: boolean;
  showEnhancedView: boolean;
  isTablet: boolean;
  campaignConfig?: Record<string, unknown>;
}

export interface CelloReferral {
  code: string;
  destination?: string;
  campaignId?: string;
  referrerFirstName?: string;
  url?: string;
  source: string;
  isDeferred: boolean;
  receivedAt: number;
}

const LINKING_ERROR =
  `The package 'cello-react-native' doesn't seem to be linked. Make sure: \n\n` +
  Platform.select({ ios: "- You have run 'pod install'\n", default: '' }) +
  '- You rebuilt the app after installing the package\n' +
  '- You are not using Expo Go\n';

const CelloReactNative = NativeModules.CelloReactNative
  ? NativeModules.CelloReactNative
  : new Proxy(
      {},
      {
        get() {
          throw new Error(LINKING_ERROR);
        },
      }
    );

const CelloEventEmitter = NativeModules.CelloEventEmitter
  ? NativeModules.CelloEventEmitter
  : new Proxy(
      {},
      {
        get() {
          throw new Error(LINKING_ERROR);
        },
      }
    );

function initialize(options: InitializeOptions): Promise<any>;
function initialize(
  productId: string,
  token: string,
  environment?: string
): Promise<any>;

function initialize(
  productIdOrOptions: string | InitializeOptions,
  token?: string,
  environment?: string
): Promise<any> {
  if (typeof productIdOrOptions === 'object') {
    const options = productIdOrOptions;
    return CelloReactNative.initialize(
      options.productId,
      options.token,
      options.environment,
      options.productUserDetails,
      options.language,
      options.themeMode
    );
  }

  // Old API doesn't support productUserDetails, language, or themeMode, pass undefined explicitly for RN bridge
  return CelloReactNative.initialize(
    productIdOrOptions,
    token!,
    environment,
    undefined,
    undefined,
    undefined
  );
}

function updateToken(token: string): Promise<any> {
  return CelloReactNative.updateToken(token);
}

function changeLanguage(language: string): Promise<any> {
  return CelloReactNative.changeLanguage(language);
}

function setThemeMode(themeMode: string): Promise<any> {
  return CelloReactNative.setThemeMode(themeMode);
}

function showFab() {
  return CelloReactNative.showFab();
}

function hideFab() {
  return CelloReactNative.hideFab();
}

function openWidget(destination?: string) {
  return CelloReactNative.openWidget(destination);
}

function hideWidget() {
  return CelloReactNative.hideWidget();
}

function shutdown() {
  return CelloReactNative.shutdown();
}

function getActiveUcc() {
  return CelloReactNative.getActiveUcc();
}

function getCampaignConfig() {
  return CelloReactNative.getCampaignConfig();
}

function getConfiguration(): Promise<CelloConfiguration | null> {
  return CelloReactNative.getConfiguration();
}

function configure(productId: string) {
  return CelloReactNative.configure(productId);
}

function handleUrl(url: string): Promise<boolean> {
  return CelloReactNative.handleUrl(url);
}

function getPendingReferral(): Promise<CelloReferral | null> {
  return CelloReactNative.getPendingReferral();
}

function setReferralCode(code: string): Promise<boolean> {
  return CelloReactNative.setReferralCode(code);
}

function clearPendingReferral() {
  return CelloReactNative.clearPendingReferral();
}

function checkPasteboardForReferral(): Promise<boolean> {
  return CelloReactNative.checkPasteboardForReferral();
}

function readPasteboardForReferral(): Promise<boolean> {
  return CelloReactNative.readPasteboardForReferral();
}

function checkInstallReferrer(): Promise<boolean> {
  return CelloReactNative.checkInstallReferrer();
}

function addListener(event: any, callback: any) {
  const eventEmitter = new NativeEventEmitter(CelloEventEmitter);
  return eventEmitter.addListener(event, callback);
}

const Cello = {
  initialize,
  updateToken,
  changeLanguage,
  setThemeMode,
  showFab,
  hideFab,
  openWidget,
  hideWidget,
  shutdown,
  getActiveUcc,
  getCampaignConfig,
  getConfiguration,
  configure,
  handleUrl,
  getPendingReferral,
  setReferralCode,
  clearPendingReferral,
  checkPasteboardForReferral,
  readPasteboardForReferral,
  checkInstallReferrer,
  addListener,
};

export const CelloEvents = {
  tokenAboutToExpire: CelloEventEmitter.TOKEN_ABOUT_TO_EXPIRE,
  tokenHasExpired: CelloEventEmitter.TOKEN_HAS_EXPIRED,
  widgetOpened: CelloEventEmitter.WIDGET_OPENED,
  widgetClosed: CelloEventEmitter.WIDGET_CLOSED,
  referralReceived: CelloEventEmitter.REFERRAL_RECEIVED,
};

const NativeCelloPasteButton =
  Platform.OS === 'ios'
    ? requireNativeComponent<ViewProps>('CelloPasteButton')
    : null;

export function CelloPasteButton(props: ViewProps) {
  return NativeCelloPasteButton ? <NativeCelloPasteButton {...props} /> : null;
}

export default Cello;
