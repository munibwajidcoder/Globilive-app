// import 'package:flutter/material.dart';
// import 'package:globilive/features/user_profile/viewmodel/edit_profile_provider.dart';
// import 'package:provider/provider.dart';

// class DatePickerFieldWidget extends StatelessWidget {
//   const DatePickerFieldWidget({super.key});

//   Future<void> _selectDate(
//       BuildContext context, EditProfileProvider provider) async {
//     final DateTime? pickedDate = await showDatePicker(
//       context: context,
//       initialDate: DateTime.now(),
//       firstDate: DateTime(1900),
//       lastDate: DateTime.now(),
//     );
//     if (pickedDate != null) {
//       provider.updateBirthday(
//           "${pickedDate.year}-${pickedDate.month}-${pickedDate.day}");
//     }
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
//                 child: Text('Birthday',
//                     style: TextStyle(fontSize: 14, color: Colors.grey)),
//               ),
//               Expanded(
//                 child: Consumer<EditProfileProvider>(
//                   builder: (context, provider, child) {
//                     return GestureDetector(
//                       onTap: () => _selectDate(context, provider),
//                       child: Text(
//                         provider.birthday ?? 'Select Birthday',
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
