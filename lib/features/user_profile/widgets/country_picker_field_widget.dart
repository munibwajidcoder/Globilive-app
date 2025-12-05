// import 'package:country_picker/country_picker.dart';
// import 'package:flutter/material.dart';
// import 'package:globilive/features/user_profile/viewmodel/edit_profile_provider.dart';
// import 'package:provider/provider.dart';

// class CountryPickerFieldWidget extends StatelessWidget {
//   const CountryPickerFieldWidget({super.key});

//   void _showCountryPicker(BuildContext context, EditProfileProvider provider) {
//     showCountryPicker(
//       context: context,
//       showPhoneCode: false,
//       onSelect: (Country country) {
//         provider.country(country.name, flag: country.flagEmoji);
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       height: 50,
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Row(
//             crossAxisAlignment: CrossAxisAlignment.center,
//             children: [
//               const SizedBox(
//                 width: 100,
//                 child: Text('Home town',
//                     style: TextStyle(fontSize: 14, color: Colors.grey)),
//               ),
//               Expanded(
//                 child: Consumer<EditProfileProvider>(
//                   builder: (context, provider, child) {
//                     return GestureDetector(
//                       onTap: () => _showCountryPicker(context, provider),
//                       child: Text(
//                         ' ${provider.country ?? 'Select Country'} '
//                         '${provider.countryFlag ?? ''}',
//                         style: const TextStyle(fontSize: 16),
//                       ),
//                     );
//                   },
//                 ),
//               ),
//             ],
//           ),
//           const Divider(
//             thickness: 1,
//             height: 20,
//             indent: 100,
//           ),
//         ],
//       ),
//     );
//   }
// }