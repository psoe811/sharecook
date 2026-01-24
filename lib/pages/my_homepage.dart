// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import '../providers/auth_provider.dart';
// import '../providers/couter_provider.dart';

// class MyHomePage extends ConsumerWidget {
//   const MyHomePage({super.key, required this.title});

//   final String title;

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final counterAsync = ref.watch(counterProvider);
//     final auth = ref.watch(authProvider);
//     final authNotifier = ref.watch(authProvider.notifier);

//     // PLACEHOLDER
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: Theme.of(context).colorScheme.inversePrimary,
//         title: Text(title),
//         actions: auth.when(
//           data: (user) => !user.isAuthenticated
//             ? [
//               Padding(
//                 padding: EdgeInsets.all(10.0),
//                 child: OutlinedButton(
//                   onPressed: () {
//                     Navigator.pushNamed(context, '/login');
//                   },
//                   child: const Text("Login"),
//                 ),
//               ),
//               Padding(
//                 padding: EdgeInsets.all(10.0),
//                 child: FilledButton(
//                   onPressed: () {
//                     Navigator.pushNamed(context, '/register');
//                   },
//                   child: const Text("Register"),
//                 ),
//               ),
//             ]
//           : [
//             Padding(
//               padding: EdgeInsets.all(10.0),
//               child: FilledButton(
//                 onPressed: () {
//                   authNotifier.logout();
//                 },
//                 child: const Text("Logout"),
//               ),
//             ),
//           ],
//           loading:() {
//             return null;
//           },
//           error: (err, stack) => [Center(child: Text('Error: $err'))],
//         ),
//       ),
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             auth.when(
//               data: (user) => user.isAuthenticated
//               ? Column(
//                 children: [
//                   Text(
//                     'Welcome ${user.username}!',
//                     textScaler: TextScaler.linear(2.5),
//                   ),
//                   SizedBox(height: MediaQuery.of(context).size.height * 0.02)
//                 ],
//               )
//               : Text(''),
//               loading: () => const CircularProgressIndicator(),
//               error: (err, stack) => Center(child: Text('Error: $err')),
//             ),
//             counterAsync.when(
//               data: (counter) => counter < 10
//               ? Column(
//                 children: [
//                   const Text('Push the Button 10 times:'),
//                   Text(
//                     '$counter',
//                     style: Theme.of(context).textTheme.headlineMedium,
//                   ),
//                 ],
//               )
//               : Text('Congrats!'),
//               loading: () => const CircularProgressIndicator(),
//               error: (err, stack) => Center(child: Text('Error: $err')),
//             ),
//           ],
//         ),
//       ),
//       floatingActionButton: counterAsync.when(
//         data: (counter) => counter < 10
//           ? FloatingActionButton(
//           onPressed: () {
//             ref.read(counterProvider.notifier).increment();
//           },
//           tooltip: 'Increment',
//           child: const Icon(Icons.add),
//         )
//         : null,
//         loading: () => const CircularProgressIndicator(),
//         error: (err, stack) => Center(child: Text('Error: $err')),
//       ),
//     );
//   }
// }
