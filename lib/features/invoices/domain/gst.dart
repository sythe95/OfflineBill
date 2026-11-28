import 'package:offline_bill/core/errors/app_failure.dart';
import 'package:offline_bill/core/money/money.dart';

const gstStates = <String, String>{
  '01': 'Jammu and Kashmir',
  '02': 'Himachal Pradesh',
  '03': 'Punjab',
  '04': 'Chandigarh',
  '05': 'Uttarakhand',
  '06': 'Haryana',
  '07': 'Delhi',
  '08': 'Rajasthan',
  '09': 'Uttar Pradesh',
  '10': 'Bihar',
  '11': 'Sikkim',
  '12': 'Arunachal Pradesh',
  '13': 'Nagaland',
  '14': 'Manipur',
  '15': 'Mizoram',
  '16': 'Tripura',
  '17': 'Meghalaya',
  '18': 'Assam',
  '19': 'West Bengal',
  '20': 'Jharkhand',
  '21': 'Odisha',
  '22': 'Chhattisgarh',
  '23': 'Madhya Pradesh',
  '24': 'Gujarat',
  '26': 'Dadra and Nagar Haveli and Daman and Diu',
  '27': 'Maharashtra',
  '29': 'Karnataka',
  '30': 'Goa',
  '31': 'Lakshadweep',
  '32': 'Kerala',
  '33': 'Tamil Nadu',
  '34': 'Puducherry',
  '35': 'Andaman and Nicobar Islands',
  '36': 'Telangana',
  '37': 'Andhra Pradesh',
  '38': 'Ladakh',
};

String? validateOptionalGstin(String? input) {
  final value = input?.trim().toUpperCase() ?? '';
  if (value.isEmpty) return null;
  if (!RegExp(r'^\d{2}[A-Z]{5}\d{4}[A-Z][1-9A-Z]Z[0-9A-Z]$').hasMatch(value) ||
      !gstStates.containsKey(value.substring(0, 2))) {
    return 'Enter a 15-character GSTIN with a valid state code';
  }
  return null;
}

void validateGstInvoice({
  required String? sellerGstin,
  required String? customerGstin,
  required String? placeOfSupply,
}) {
  if (sellerGstin == null ||
      sellerGstin.trim().isEmpty ||
      validateOptionalGstin(sellerGstin) != null) {
    throw const ValidationFailure(
      message: 'Add a valid seller GSTIN in Business Profile before issuing.',
      code: 'GST_SELLER_REQUIRED',
    );
  }
  if (!gstStates.containsKey(placeOfSupply)) {
    throw const ValidationFailure(
      message: 'Select the GST place of supply before issuing.',
      code: 'GST_PLACE_REQUIRED',
    );
  }
  final customerError = validateOptionalGstin(customerGstin);
  if (customerError != null) {
    throw ValidationFailure(
        message: customerError, code: 'GST_CUSTOMER_INVALID');
  }
}

Map<String, Money> gstComponents(
    String? sellerGstin, String? place, Money total) {
  if (sellerGstin == null || sellerGstin.length < 2 || place == null) {
    return {'GST': total};
  }
  if (!sellerGstin.startsWith(place)) return {'IGST': total};
  final central = Money.fromPaise(total.paise ~/ 2 + total.paise % 2);
  const unionTerritories = {'04', '26', '31', '35', '38'};
  return {
    'CGST': central,
    unionTerritories.contains(place) ? 'UTGST' : 'SGST': total - central,
  };
}

String gstRateLabel(int bps) =>
    '${bps % 100 == 0 ? bps ~/ 100 : bps / 100}%';
