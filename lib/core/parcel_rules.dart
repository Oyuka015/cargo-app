import '../models/app_user.dart';
import '../models/parcel.dart';
import '../models/parcel_status.dart'; 


class ParcelRules { 
  static bool canView(AppUser user, Parcel parcel) =>
    user.isAdmin || parcel.ownerId == user.id;
 
  static bool canEditOrDelete(AppUser user, Parcel parcel) =>
    !user.isAdmin &&
    parcel.ownerId == user.id &&
    parcel.status == ParcelStatus.registered;

  static bool canSetWeight(AppUser user, Parcel parcel) =>
    user.isAdmin && parcel.status == ParcelStatus.atWarehouse;
 
  static String? advanceError(
    AppUser user,
    Parcel parcel,
    ParcelStatus target,
  ) {
    if (!user.isAdmin) return 'Төлөвийг зөвхөн админ солино';
    if (parcel.status.next != target) {
      return 'Төлөвийг зөвхөн нэг алхам урагшлуулна';
    }
    if (target == ParcelStatus.inTransit && parcel.weightGrams == null) {
      return 'Эхлээд ачааны жинг бүртгэнэ үү';
    }
    return null;
  }
}