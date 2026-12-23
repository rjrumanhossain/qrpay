/// Bridge barrel — common API models. Feature-specific models stay in
/// `lib/backend/model/{feature}/` and should be imported directly from there;
/// this barrel only re-exports the models shared across modules.
///
/// Each file also declares its own nested `Message` class — those collide, so
/// only the top-level model classes are re-exported. Import the source file
/// directly if you need its `Message`.
library;

export 'package:qrpay/backend/model/common/common_success_model.dart'
    show CommonSuccessModel;
export 'package:qrpay/backend/model/common/error_message_model.dart'
    show ErrorResponse;
export 'package:qrpay/backend/model/common/maintenance_model.dart'
    show MaintenanceModel;
