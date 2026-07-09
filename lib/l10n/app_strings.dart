/// All localisation string keys used across the app.
/// Every hardcoded user-facing string must map to one of these constants.
abstract class S {
  // ── App ──────────────────────────────────────────────────────────────────
  static const appName = 'appName';
  static const appTagline = 'appTagline';

  // ── Auth ─────────────────────────────────────────────────────────────────
  static const phoneNumber = 'phoneNumber';
  static const phoneHint = 'phoneHint';
  static const phoneError = 'phoneError';
  static const openShop = 'openShop';
  static const orDivider = 'orDivider';
  static const loginWithGoogle = 'loginWithGoogle';
  static const dataPrivacyNote = 'dataPrivacyNote';

  // ── Language picker ───────────────────────────────────────────────────────
  static const selectLanguage = 'selectLanguage';
  static const langEnglish = 'langEnglish';
  static const langUrdu = 'langUrdu';
  static const langRomanUrdu = 'langRomanUrdu';

  // ── Bottom nav ────────────────────────────────────────────────────────────
  static const navDashboard = 'navDashboard';
  static const navRegister = 'navRegister';
  static const navCalendar = 'navCalendar';
  static const navCustomers = 'navCustomers';

  // ── Dashboard ─────────────────────────────────────────────────────────────
  static const dashTitle = 'dashTitle';
  static const greetingMorning = 'greetingMorning';
  static const greetingAfternoon = 'greetingAfternoon';
  static const greetingEvening = 'greetingEvening';
  static const todayStatus = 'todayStatus';
  static const workloadSection = 'workloadSection';
  static const financialSection = 'financialSection';
  static const stressMeterSection = 'stressMeterSection';
  static const allClear = 'allClear';
  static const allClearSub = 'allClearSub';
  static const urgentOrders = 'urgentOrders';
  static const urgentSub = 'urgentSub';
  static const overdueAlert = 'overdueAlert';
  static const statusCutting = 'statusCutting';
  static const statusStitching = 'statusStitching';
  static const statusTrial = 'statusTrial';
  static const statusReady = 'statusReady';
  static const statusOverdue = 'statusOverdue';
  static const statusDelivered = 'statusDelivered';
  static const suitCountSingle = 'suitCountSingle';
  static const suitCountPlural = 'suitCountPlural';
  static const received = 'received';
  static const pending = 'pending';
  static const quickActionVoice = 'quickActionVoice';
  static const quickActionQuick = 'quickActionQuick';
  static const quickActionNew = 'quickActionNew';

  // ── Register ──────────────────────────────────────────────────────────────
  static const registerTitle = 'registerTitle';
  static const searchHint = 'searchHint';
  static const filterAll = 'filterAll';
  static const noOrders = 'noOrders';
  static const noOrdersSub = 'noOrdersSub';
  static const newOrder = 'newOrder';
  static const voiceEntry = 'voiceEntry';
  static const quickEntry = 'quickEntry';
  static const balanceDue = 'balanceDue';
  static const total = 'total';
  static const counter = 'counter';
  static const overdueTag = 'overdueTag';
  static const overdueAction = 'overdueAction';
  static const swipeWhatsApp = 'swipeWhatsApp';

  // ── Order card pipeline labels ─────────────────────────────────────────
  static const pipelineCutting = 'pipelineCutting';
  static const pipelineStitching = 'pipelineStitching';
  static const pipelineTrial = 'pipelineTrial';
  static const pipelineReady = 'pipelineReady';

  // ── Quick Entry Sheet ─────────────────────────────────────────────────────
  static const quickEntryTitle = 'quickEntryTitle';
  static const quickEntrySub = 'quickEntrySub';
  static const customerName = 'customerName';
  static const customerNameHint = 'customerNameHint';
  static const phoneOptional = 'phoneOptional';
  static const suitType = 'suitType';
  static const totalAmount = 'totalAmount';
  static const advancePaid = 'advancePaid';
  static const deliveryDate = 'deliveryDate';
  static const saveOrder = 'saveOrder';
  static const nameRequired = 'nameRequired';
  static const orderSaved = 'orderSaved';

  // ── Voice Entry ───────────────────────────────────────────────────────────
  static const voiceTitle = 'voiceTitle';
  static const voicePrompt = 'voicePrompt';
  static const voiceListening = 'voiceListening';
  static const voiceStop = 'voiceStop';
  static const voiceProcessing = 'voiceProcessing';
  static const voicePreviewTitle = 'voicePreviewTitle';
  static const voicePreviewSub = 'voicePreviewSub';
  static const voiceMissingFields = 'voiceMissingFields';
  static const voiceRetry = 'voiceRetry';
  static const voiceSave = 'voiceSave';
  static const voiceErrorTitle = 'voiceErrorTitle';
  static const voiceErrorSub = 'voiceErrorSub';
  static const voiceRetryBtn = 'voiceRetryBtn';
  static const voiceMicBtn = 'voiceMicBtn';
  static const voiceExample1 = 'voiceExample1';
  static const voiceExample2 = 'voiceExample2';
  static const voiceExample3 = 'voiceExample3';

  // ── Customer Identification ───────────────────────────────────────────────
  static const customerIdTitle = 'customerIdTitle';
  static const customerIdHeader = 'customerIdHeader';
  static const customerNameLabel = 'customerNameLabel';
  static const customerNameEx = 'customerNameEx';
  static const customerNameReq = 'customerNameReq';
  static const customerPhoneLabel = 'customerPhoneLabel';
  static const customerPhoneErr = 'customerPhoneErr';
  static const customerAutoHint = 'customerAutoHint';
  static const startMeasurements = 'startMeasurements';

  // ── Customer List ─────────────────────────────────────────────────────────
  static const customerListTitle = 'customerListTitle';
  static const customerSearchHint = 'customerSearchHint';
  static const noCustomers = 'noCustomers';
  static const deleteProfile = 'deleteProfile';
  static const deleteConfirm = 'deleteConfirm';
  static const cancelBtn = 'cancelBtn';
  static const deleteBtn = 'deleteBtn';
  static const totalLabel = 'totalLabel';
  static const addCustomerTitle = 'addCustomerTitle';
  static const addCustomerSub = 'addCustomerSub';
  static const addCustomerBtn = 'addCustomerBtn';
  static const addCustomerFabTooltip = 'addCustomerFabTooltip';
  static const customerAddedSuccess = 'customerAddedSuccess';
  static const customerDuplicatePhone = 'customerDuplicatePhone';
  static const customerPhoneOptional = 'customerPhoneOptional';

  // ── Customer Profile ──────────────────────────────────────────────────────
  static const customerProfileTitle = 'customerProfileTitle';
  static const noPhone = 'noPhone';
  static const whatsappBtn = 'whatsappBtn';
  static const callBtn = 'callBtn';
  static const currentMeasurements = 'currentMeasurements';
  static const orderHistory = 'orderHistory';
  static const noMeasurements = 'noMeasurements';
  static const addSizes = 'addSizes';
  static const editSizes = 'editSizes';
  static const noOrdersYet = 'noOrdersYet';
  static const reorder = 'reorder';
  static const loading = 'loading';
  // measurement labels
  static const mLength = 'mLength';
  static const mChest = 'mChest';
  static const mWaist = 'mWaist';
  static const mShoulder = 'mShoulder';
  static const mSleeves = 'mSleeves';
  static const mCollar = 'mCollar';
  static const mGheera = 'mGheera';
  static const mShalwar = 'mShalwar';
  static const mMori = 'mMori';

  // ── Order Detail ──────────────────────────────────────────────────────────
  static const measurements = 'measurements';
  static const instructionsLabel = 'instructionsLabel';
  static const instructionsHint = 'instructionsHint';
  static const referencePhotos = 'referencePhotos';
  static const designReferencePhotos = 'designReferencePhotos';
  static const designReferencePhotosHint = 'designReferencePhotosHint';
  static const addPhoto = 'addPhoto';
  static const noPhotos = 'noPhotos';
  static const takePhoto = 'takePhoto';
  static const fromGallery = 'fromGallery';
  static const editFinancials = 'editFinancials';

  // ── Measurement Wizard ────────────────────────────────────────────────────
  static const wizardTitle = 'wizardTitle';
  static const stepKameez = 'stepKameez';
  static const stepShalwar = 'stepShalwar';
  static const stepPhotos = 'stepPhotos';
  static const stepDetails = 'stepDetails';
  static const nextParam = 'nextParam';
  static const backBtn = 'backBtn';
  static const nextBtn = 'nextBtn';
  static const saveBtn = 'saveBtn';
  static const orderDetails = 'orderDetails';
  static const suitCategory = 'suitCategory';
  static const basePriceLabel = 'basePriceLabel';
  static const advancePaidLabel = 'advancePaidLabel';
  static const deliveryDeadline = 'deliveryDeadline';
  static const selectDate = 'selectDate';
  static const sizesUpdated = 'sizesUpdated';
  static const orderCreated = 'orderCreated';
  static const fabricPhoto = 'fabricPhoto';
  static const designPhoto = 'designPhoto';

  // ── Delivery Calendar ─────────────────────────────────────────────────────
  static const calendarTitle = 'calendarTitle';
  static const noDeliveryToday = 'noDeliveryToday';
  static const ordersCount = 'ordersCount';

  // ── Shop Settings ─────────────────────────────────────────────────────────
  static const settingsTitle = 'settingsTitle';
  static const generalInfo = 'generalInfo';
  static const shopName = 'shopName';
  static const shopNameHint = 'shopNameHint';
  static const tailoringFees = 'tailoringFees';
  static const tailoringFeesSub = 'tailoringFeesSub';
  static const saveSettings = 'saveSettings';
  static const requiredField = 'requiredField';
  static const mustBeNumber = 'mustBeNumber';
  static const settingsSaved = 'settingsSaved';
  static const languageSection = 'languageSection';

  // ── WhatsApp Sheet ────────────────────────────────────────────────────────
  static const waTitle = 'waTitle';
  static const waNoPhone = 'waNoPhone';
  static const waNoPhoneWarn = 'waNoPhoneWarn';
  static const waBooking = 'waBooking';
  static const waBookingSub = 'waBookingSub';
  static const waReady = 'waReady';
  static const waReadySub = 'waReadySub';
  static const waDelivery = 'waDelivery';
  static const waDeliverySub = 'waDeliverySub';
  static const waPayment = 'waPayment';
  static const waPaymentSub = 'waPaymentSub';
  static const waOverdue = 'waOverdue';
  static const waOverdueSub = 'waOverdueSub';
  static const remind = 'remind';

  // ── Outstanding Balance Sheet ─────────────────────────────────────────────
  static const obTitle = 'obTitle';
  static const obSub = 'obSub';
  static const obGrandTotal = 'obGrandTotal';
  static const obAllClear = 'obAllClear';
  static const obAllClearSub = 'obAllClearSub';

  // ── Snackbars / misc ──────────────────────────────────────────────────────
  static const statusUpdated = 'statusUpdated';
  static const orderUpdated = 'orderUpdated';
  static const exportBackup = 'exportBackup';
  static const dayLate = 'dayLate';
  static const dayLeft = 'dayLeft';
  static const daysLeft = 'daysLeft';
  static const daysLate = 'daysLate';
  static const todayLabel = 'todayLabel';

  // ── Main layout / dashboard extras ───────────────────────────────────────
  static const dashNeedsAttention = 'dashNeedsAttention';
  static const dashAllCaughtUp = 'dashAllCaughtUp';
  static const monthlyRevenue = 'monthlyRevenue';
  static const newOrderBtn = 'newOrderBtn';
  static const voiceEntryTooltip = 'voiceEntryTooltip';

  // ── Voice entry (extended UI) ─────────────────────────────────────────────
  static const voiceOrderTitle = 'voiceOrderTitle';
  static const voiceIdleHeadline = 'voiceIdleHeadline';
  static const voiceIdleSub = 'voiceIdleSub';
  static const voiceExamplesLabel = 'voiceExamplesLabel';
  static const voiceAppWillHear = 'voiceAppWillHear';
  static const voiceChipName = 'voiceChipName';
  static const voiceChipPhone = 'voiceChipPhone';
  static const voiceChipSuit = 'voiceChipSuit';
  static const voiceChipCount = 'voiceChipCount';
  static const voiceChipAdvance = 'voiceChipAdvance';
  static const voiceChipDelivery = 'voiceChipDelivery';
  static const voiceTapSpeak = 'voiceTapSpeak';
  static const voiceListeningPlaceholder = 'voiceListeningPlaceholder';
  static const voicePauseHint = 'voicePauseHint';
  static const voiceDoneProcess = 'voiceDoneProcess';
  static const voiceProcessingSub = 'voiceProcessingSub';
  static const voiceReviewBanner = 'voiceReviewBanner';
  static const voiceSectionCustomer = 'voiceSectionCustomer';
  static const voiceSectionOrder = 'voiceSectionOrder';
  static const voiceLabelName = 'voiceLabelName';
  static const voiceLabelPhone = 'voiceLabelPhone';
  static const voiceLabelCount = 'voiceLabelCount';
  static const voiceLabelTotal = 'voiceLabelTotal';
  static const voiceLabelAdvance = 'voiceLabelAdvance';
  static const voiceSaving = 'voiceSaving';
  static const voiceSaveOrderBtn = 'voiceSaveOrderBtn';
  static const voiceUnsavedTitle = 'voiceUnsavedTitle';
  static const voiceUnsavedContent = 'voiceUnsavedContent';
  static const voiceKeepWorking = 'voiceKeepWorking';
  static const voiceDiscard = 'voiceDiscard';
  static const voiceNameRequired = 'voiceNameRequired';
  static const voicePhoneInvalid = 'voicePhoneInvalid';
  static const voiceMinOne = 'voiceMinOne';
  static const voiceValidAmount = 'voiceValidAmount';
  static const voiceAdvanceTooHigh = 'voiceAdvanceTooHigh';
  static const voiceExample4 = 'voiceExample4';

  // ── Measurement wizard (custom fields) ────────────────────────────────────
  static const stepSizes = 'stepSizes';
  static const commonMeasurementsTitle = 'commonMeasurementsTitle';
  static const commonMeasurementsSub = 'commonMeasurementsSub';
  static const customMeasurementsTitle = 'customMeasurementsTitle';
  static const customMeasurementsSub = 'customMeasurementsSub';
  static const addCustomField = 'addCustomField';
  static const requiredBadge = 'requiredBadge';
  static const measurementNameLabel = 'measurementNameLabel';
  static const measurementValueLabel = 'measurementValueLabel';
  static const measurementNameHint = 'measurementNameHint';
  static const measurementValueHint = 'measurementValueHint';
  static const addMeasurementsTitle = 'addMeasurementsTitle';
  static const addMeasurementsSub = 'addMeasurementsSub';

  // ── Phone / quick entry extras ────────────────────────────────────────────
  static const phoneNumberLabel = 'phoneNumberLabel';
  static const phoneHintPk = 'phoneHintPk';
  static const phoneRequired = 'phoneRequired';
  static const amountRequired = 'amountRequired';

  // ── Customer profile extras ───────────────────────────────────────────────
  static const tapAvatarHint = 'tapAvatarHint';
  static const cloneOrderLabel = 'cloneOrderLabel';

  // ── Order detail / misc dialogs ───────────────────────────────────────────
  static const deleteOrderTitle = 'deleteOrderTitle';
  static const deleteOrderConfirm = 'deleteOrderConfirm';
  static const deleteOrderSuccess = 'deleteOrderSuccess';
  static const counterViewTitle = 'counterViewTitle';
  static const digitalReceiptTitle = 'digitalReceiptTitle';
  static const digitalReceiptOfficial = 'digitalReceiptOfficial';
  static const balanceRemaining = 'balanceRemaining';
  static const receiptThanks = 'receiptThanks';
  static const receiptTrust = 'receiptTrust';
  static const noMeasurementsRecorded = 'noMeasurementsRecorded';
  static const exportBackupTitle = 'exportBackupTitle';
  static const exportBackupContent = 'exportBackupContent';
  static const exportFormatPrompt = 'exportFormatPrompt';
  static const exportFormatJson = 'exportFormatJson';
  static const exportFormatCsv = 'exportFormatCsv';
  static const saveToDevice = 'saveToDevice';
  static const shareBtn = 'shareBtn';
  static const confirmImportTitle = 'confirmImportTitle';
  static const confirmImportContent = 'confirmImportContent';
  static const importBtn = 'importBtn';
  static const importSuccess = 'importSuccess';
  static const exportFailed = 'exportFailed';
  static const importFailed = 'importFailed';
  static const backupSaved = 'backupSaved';
  static const backupSavedSingle = 'backupSavedSingle';
  static const backupSavedCsv = 'backupSavedCsv';
  static const backupGenerated = 'backupGenerated';
  static const backupGeneratedHint = 'backupGeneratedHint';
  static const advancedExportTitle = 'advancedExportTitle';
  static const advancedExportSubtitle = 'advancedExportSubtitle';
  static const advancedExportStep1 = 'advancedExportStep1';
  static const advancedExportStep2 = 'advancedExportStep2';
  static const exportFormatDbTitle = 'exportFormatDbTitle';
  static const exportFormatDbDesc = 'exportFormatDbDesc';
  static const exportFormatExcelTitle = 'exportFormatExcelTitle';
  static const exportFormatExcelDesc = 'exportFormatExcelDesc';
  static const exportFormatJsonTitle = 'exportFormatJsonTitle';
  static const exportFormatJsonDesc = 'exportFormatJsonDesc';
  static const exportFormatRecommended = 'exportFormatRecommended';
  static const exportSaveOnPhone = 'exportSaveOnPhone';
  static const exportShareElsewhere = 'exportShareElsewhere';
  static const dashBackupSection = 'dashBackupSection';
  static const dashImportBtn = 'dashImportBtn';
  static const dashImportBtnSub = 'dashImportBtnSub';
  static const dashExportBtn = 'dashExportBtn';
  static const dashExportBtnSub = 'dashExportBtnSub';
  static const backupStorageNotReady = 'backupStorageNotReady';
  static const backupEmptySnapshot = 'backupEmptySnapshot';
  static const backupFileMissing = 'backupFileMissing';
  static const backupInvalidExtension = 'backupInvalidExtension';
  static const backupInvalidFile = 'backupInvalidFile';
  static const exportShareStarted = 'exportShareStarted';
  static const exportShareStartedSub = 'exportShareStartedSub';
  static const exportInProgress = 'exportInProgress';
  static const exportInProgressSub = 'exportInProgressSub';
  static const confirmImportDbContent = 'confirmImportDbContent';
  static const importPickFile = 'importPickFile';
  static const importPickFileSub = 'importPickFileSub';
  static const importJsonSuccessSub = 'importJsonSuccessSub';
  static const importCsvTitle = 'importCsvTitle';
  static const importCsvContent = 'importCsvContent';
  static const importCsvSuccess = 'importCsvSuccess';
  static const importCsvSuccessSub = 'importCsvSuccessSub';
  static const importCsvEmpty = 'importCsvEmpty';
  static const waTemplatesTitle = 'waTemplatesTitle';
  static const waTemplatesReset = 'waTemplatesReset';
  static const waTemplatesHow = 'waTemplatesHow';
  static const waTemplatesHowSub = 'waTemplatesHowSub';
  static const waTemplatesUseInMsg = 'waTemplatesUseInMsg';
  static const waTemplatesYourMsg = 'waTemplatesYourMsg';
  static const waTemplatesAutoBlock = 'waTemplatesAutoBlock';
  static const waTemplatesAutoBlockSub = 'waTemplatesAutoBlockSub';
  static const waTemplatesPreview = 'waTemplatesPreview';
  static const waTemplatesSection = 'waTemplatesSection';
  static const waTemplatesSectionSub = 'waTemplatesSectionSub';
  static const counterReceiptBtn = 'counterReceiptBtn';
  static const counterBackBtn = 'counterBackBtn';
  static const noPhoneSaved = 'noPhoneSaved';
  static const ordersWord = 'ordersWord';
  static const copiedLabel = 'copiedLabel';
  static const invalidTemplate = 'invalidTemplate';
  static const templatesSaved = 'templatesSaved';
  static const bookingConfirmedTemplate = 'bookingConfirmedTemplate';
  static const readyPickupTemplate = 'readyPickupTemplate';
  static const overdueFollowupTemplate = 'overdueFollowupTemplate';
  static const paymentReminderTemplate = 'paymentReminderTemplate';
  static const deliveryTodayTemplate = 'deliveryTodayTemplate';
  static const writeMsgHint = 'writeMsgHint';
  static const avatarUpdated = 'avatarUpdated';
  static const avatarUpdatedSub = 'avatarUpdatedSub';
  static const customerDeleted = 'customerDeleted';
  static const customerDeletedSub = 'customerDeletedSub';
  static const noOrdersWord = 'noOrdersWord';
  static const allSettledPending = 'allSettledPending';
  static const whatsAppNotFound = 'whatsAppNotFound';
  static const couldNotOpenWhatsApp = 'couldNotOpenWhatsApp';
  static const couldNotOpenPhone = 'couldNotOpenPhone';
  static const noPhoneForCustomer = 'noPhoneForCustomer';
  static const orderDarjHoGaya = 'orderDarjHoGaya';
  static const addOneMeasurement = 'addOneMeasurement';
  static const sizesUpdatedSub = 'sizesUpdatedSub';
  static const orderCreatedSub = 'orderCreatedSub';
  static const fullOrderWizard = 'fullOrderWizard';

  // ── Onboarding guide ──────────────────────────────────────────────────────
  static const guideWelcomeTitle = 'guideWelcomeTitle';
  static const guideWelcomeSub = 'guideWelcomeSub';
  static const guideOrderTitle = 'guideOrderTitle';
  static const guideOrderSub = 'guideOrderSub';
  static const guideStatusTitle = 'guideStatusTitle';
  static const guideStatusSub = 'guideStatusSub';
  static const guideCustomersTitle = 'guideCustomersTitle';
  static const guideCustomersSub = 'guideCustomersSub';
  static const guideNextBtn = 'guideNextBtn';
  static const guideStartBtn = 'guideStartBtn';
  static const guideSkipBtn = 'guideSkipBtn';

  // ── Worker WhatsApp share ─────────────────────────────────────────────────
  static const workerShareTitle = 'workerShareTitle';
  static const workerShareSub = 'workerShareSub';
  static const workerShareCardSub = 'workerShareCardSub';
  static const workerShareImageSub = 'workerShareImageSub';
  static const workerShareImagePreviewTitle = 'workerShareImagePreviewTitle';
  static const workerShareImagePreviewHint = 'workerShareImagePreviewHint';
  static const workerShareImageBtn = 'workerShareImageBtn';
  static const workerSharePickWorker = 'workerSharePickWorker';
  static const workerSharePhoneHint = 'workerSharePhoneHint';
  static const workerShareSendBtn = 'workerShareSendBtn';
  static const workerShareEmptyHint = 'workerShareEmptyHint';
  static const workerShareDropdownHint = 'workerShareDropdownHint';
  static const workerShareSelectRequired = 'workerShareSelectRequired';
  static const workerShareSelectRequiredSub = 'workerShareSelectRequiredSub';

  static const dashKarigarTitle = 'dashKarigarTitle';
  static const dashKarigarSub = 'dashKarigarSub';

  // ── Workers (Karigar) management ──────────────────────────────────────────
  static const workersTitle = 'workersTitle';
  static const workersSettingsTitle = 'workersSettingsTitle';
  static const workersSettingsSub = 'workersSettingsSub';
  static const workersEmptyTitle = 'workersEmptyTitle';
  static const workersEmptySub = 'workersEmptySub';
  static const addWorkerTitle = 'addWorkerTitle';
  static const editWorkerTitle = 'editWorkerTitle';
  static const addWorkerSub = 'addWorkerSub';
  static const workerNameLabel = 'workerNameLabel';
  static const workerNameHint = 'workerNameHint';
  static const workerNameRequired = 'workerNameRequired';
  static const workerPhoneLabel = 'workerPhoneLabel';
  static const addWorkerBtn = 'addWorkerBtn';
  static const saveWorkerBtn = 'saveWorkerBtn';
  static const workerAdded = 'workerAdded';
  static const workerUpdated = 'workerUpdated';
  static const workerDeleted = 'workerDeleted';
  static const workerDuplicatePhone = 'workerDuplicatePhone';
  static const deleteWorkerTitle = 'deleteWorkerTitle';
  static const deleteWorkerConfirm = 'deleteWorkerConfirm';
  static const workerShareGoAdd = 'workerShareGoAdd';

  static const updateStatusTitle = 'updateStatusTitle';
  static const statusTapHint = 'statusTapHint';

  // ── Payments ──────────────────────────────────────────────────────────────
  static const markPaidBtn = 'markPaidBtn';
  static const markPaidSuccess = 'markPaidSuccess';
  static const markPaidSuccessSub = 'markPaidSuccessSub';
  static const paymentOnDeliveryTitle = 'paymentOnDeliveryTitle';
  static const paymentOnDeliverySub = 'paymentOnDeliverySub';
  static const paymentStillPending = 'paymentStillPending';
  static const paymentSettled = 'paymentSettled';
  static const collectPaymentTitle = 'collectPaymentTitle';
  static const tapBalanceHint = 'tapBalanceHint';
}
