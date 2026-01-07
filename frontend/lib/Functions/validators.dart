

String? validateEmail(String? email){
  if(email == null || email.isEmpty){
    return "Email is required";
  }else if(!email.toString().contains("@")){
    return "Invalid Email";
  }
  else if(!email.toString().contains(".com")){
    return"Invalid Email";
  }
  return null;
}

String? validatePass(String? pass){
  if(pass == null || pass.isEmpty){
    return "Password required";
  }
  return null;
}

String? validateConfirmPass(String? pass, String? pass2) {
  if (pass != pass2) {
    return "Password does not match";
  }
  return null;
}

String? validateName(String? name) {
  if (name == null || name.isEmpty) {
    return "Name is required.";
  } else if (name.toString().length < 3) {
    return "Name is too short.";
  }
  return null;
}