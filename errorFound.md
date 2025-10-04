 grep -nE '(GET|POST|/user|401|403|redirect|GoRouter|go_router|Unauthorized|AuthException|logout)' /tmp/ghc_login.log | tail -n 300
4:I/flutter ( 6845): method: POST
yonassayfu@MacBookAir:~/VSProject/gerayehealthcare$ grep -nE '(GET|POST|/user|401|403|redirect|GoRouter|go_router|Unauthorized|AuthException|logout)' /tmp/ghc_login.log | tail -n 300
4:I/flutter ( 6845): method: POST
43:I/flutter ( 6845): method: POST
60:I/flutter ( 6845): DioException [bad response]: This exception was thrown because the response has a status code of 401 and RequestOptions.validateStatus was configured to throw for this status code.
61:I/flutter ( 6845): The status code of 401 has the following meaning: "Client error - the request contains bad syntax or cannot be fulfilled"
yonassayfu@MacBookAir:~/VSProject/gerayehealthcare$ rm -f /tmp/ghc_login_full.log
flutter logs -d emulator-5554 2>&1 | tee /tmp/ghc_login_full.logyonassayfu@MacBookAir:~/VSProject/gerayehealthcare$ flutter logs -d emulator-5554 2>&1 | tee /tmp/ghc_login_full.log
AndroidManifest.xml could not be found.
Please check /Users/yonassayfu/VSProject/gerayehealthcare/android/AndroidManifest.xml for errors.
Showing sdk gphone64 arm64 logs:
I/flutter ( 6845): *** Request ***
I/flutter ( 6845): uri: http://10.0.2.2:8000/api/v1/login
I/flutter ( 6845): method: POST
I/flutter ( 6845): responseType: ResponseType.json
I/flutter ( 6845): followRedirects: true
I/flutter ( 6845): persistentConnection: true
I/flutter ( 6845): connectTimeout: 0:00:30.000000
I/flutter ( 6845): sendTimeout: 0:00:30.000000
I/flutter ( 6845): receiveTimeout: 0:00:30.000000
I/flutter ( 6845): receiveDataWhenStatusError: true
I/flutter ( 6845): extra: {}
I/flutter ( 6845): headers:
I/flutter ( 6845):  Content-Type: application/json
I/flutter ( 6845):  Accept: application/json
I/flutter ( 6845): data:
I/flutter ( 6845): {email: superadmin@gerayehealthcare.com, password: SuperAdmin123!, rememberMe: false}
I/flutter ( 6845): 
I/flutter ( 6845): *** Response ***
I/flutter ( 6845): uri: http://10.0.2.2:8000/api/v1/login
I/flutter ( 6845): Response Text:
I/flutter ( 6845): {"access_token":"10|6WN0IzzjZc9mR0cpHX1gzfRNXZX1N2np0ZOnxQbfab58beeb","token_type":"Bearer","abilities":["*"],"user":{"id":1,"name":"Super Admin","email":"superadmin@gerayehealthcare.com","roles":["super-admin"],"permissions":["view patients","create patients","edit patients","delete patients","export patients","view staff","create staff","edit staff","delete staff","export staff","view staff schedules","manage staff schedules","view staff availabilities","create staff availabilities","edit staff availabilities","delete staff availabilities","view leave requests","create leave requests","edit leave requests","approve leave requests","view users","create users","edit users","delete users","export users","view roles","create roles","edit roles","delete roles","assign roles","manage permissions","manage roles","manage users","view assignments","create assignments","edit assignments","delete assignments","view task delegations","create task delegations","edit task delegations","delete task delegations","view_any
I/flutter ( 6845): 
I/flutter ( 6845): *** Request ***
I/flutter ( 6845): uri: http://10.0.2.2:8000/api/v1/login
I/flutter ( 6845): method: POST
I/flutter ( 6845): responseType: ResponseType.json
I/flutter ( 6845): followRedirects: true
I/flutter ( 6845): persistentConnection: true
I/flutter ( 6845): connectTimeout: 0:00:30.000000
I/flutter ( 6845): sendTimeout: 0:00:30.000000
I/flutter ( 6845): receiveTimeout: 0:00:30.000000
I/flutter ( 6845): receiveDataWhenStatusError: true
I/flutter ( 6845): extra: {}
I/flutter ( 6845): headers:
I/flutter ( 6845):  Content-Type: application/json
I/flutter ( 6845):  Accept: application/json
I/flutter ( 6845): data:
I/flutter ( 6845): {email: superadmin@gerayehealthcare.com, password: Superadmin123!, rememberMe: false}
I/flutter ( 6845): 
I/flutter ( 6845): *** DioException ***:
I/flutter ( 6845): uri: http://10.0.2.2:8000/api/v1/login
I/flutter ( 6845): DioException [bad response]: This exception was thrown because the response has a status code of 401 and RequestOptions.validateStatus was configured to throw for this status code.
I/flutter ( 6845): The status code of 401 has the following meaning: "Client error - the request contains bad syntax or cannot be fulfilled"
I/flutter ( 6845): Read more about status codes at https://developer.mozilla.org/en-US/docs/Web/HTTP/Status
I/flutter ( 6845): In order to resolve this exception you typically have either to verify and fix your request code or you have to fix the server code.
I/flutter ( 6845): uri: http://10.0.2.2:8000/api/v1/login
I/flutter ( 6845): Response Text:
I/flutter ( 6845): {"message":"Invalid login details"}
I/flutter ( 6845): 
I/flutter ( 6845): 


flutter analyze/
  flutter format lib/presentation providers/auth_provider.dart