import 'package:flutter/material.dart';
import 'package:moviesqlitemvvm/viewmodels/auth_view_model.dart';
import 'package:moviesqlitemvvm/views/auth/login_view.dart';
import 'package:moviesqlitemvvm/views/home_view.dart';
import 'package:provider/provider.dart';

class RegisterView extends StatelessWidget {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<AuthViewModel>(context);
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    return Scaffold(
      appBar: AppBar(title: Text("Registrazione"),),
      body: vm.isLoading ? const Center(child: CircularProgressIndicator(),)
      : Padding(padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          //*textfiled per email
          TextField(
            controller: emailController,
            decoration: InputDecoration(labelText: 'Email'),
            keyboardType: TextInputType.emailAddress,
          ),
          //*textfiedl per la password
          TextField(
            controller: passwordController,
            decoration: InputDecoration(labelText: 'Password'),
            obscureText: true,

          ),
          ElevatedButton(onPressed: ()async{
            await vm.register(emailController.text, passwordController.text);
            if (vm.session != null && context.mounted) {
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_)=> HomeView()));
            }
          }, child: Text("registrati")),
          TextButton(onPressed: (){
            Navigator.push(context, MaterialPageRoute(builder: (_)=> LoginView()));
          }, child: const Text("hai un account? Loggati!"))
        ],
      ),
      )
    );
  }
}
