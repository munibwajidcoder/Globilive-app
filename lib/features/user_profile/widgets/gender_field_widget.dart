// import 'package:flutter/material.dart';
// import 'package:globilive/features/user_profile/viewmodel/edit_profile_provider.dart';
// import 'package:provider/provider.dart';

// class GenderFieldWidget extends StatelessWidget {
//   const GenderFieldWidget({super.key});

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
//                 child: Text('Gender',
//                     style: TextStyle(fontSize: 14, color: Colors.grey)),
//               ),
//               Expanded(
//                 child: Consumer<EditProfileProvider>(
//                   builder: (context, provider, child) {
//                     return GestureDetector(
//                       onTap: () {
//                         _showGenderBottomSheet(context, provider);
//                       },
//                       child: Text(
//                         provider.gender,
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

//   void _showGenderBottomSheet(
//       BuildContext context, EditProfileProvider provider) {
//     showModalBottomSheet(
//       context: context,
//       builder: (BuildContext context) {
//         return Column(
//           mainAxisSize: MainAxisSize.min,
//           children: ['Male', 'Female', 'Other'].map((String gender) {
//             return ListTile(
//               title: Text(gender),
//               onTap: () {
//                 provider.updateGender(gender);
//                 Navigator.pop(context);
//               },
//             );
//           }).toList(),
//         );
//       },
//     );
//   }
// }