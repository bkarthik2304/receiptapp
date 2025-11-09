// main.dart
import 'dart:convert';
import 'dart:typed_data';
import 'dart:math';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:signature/signature.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';

// Keep your receiptHistory variable (optional local store)
List<Map<String, dynamic>> receiptHistory = [];

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(ReceiptApp());
}

class ReceiptApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Receipt App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color.fromARGB(255, 36, 129, 228),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Times New Roman',
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(
              color: Color.fromARGB(255, 36, 129, 228),
              width: 2,
            ),
          ),
          labelStyle: TextStyle(color: Color.fromARGB(255, 36, 129, 228)),
          floatingLabelStyle: TextStyle(color: Color.fromARGB(255, 36, 129, 228)),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color.fromARGB(255, 36, 129, 228),
            foregroundColor: Colors.white,
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color.fromARGB(255, 36, 129, 228),
            side: const BorderSide(color: Color.fromARGB(255, 36, 129, 228)),
          ),
        ),
        checkboxTheme: CheckboxThemeData(
          fillColor: MaterialStateProperty.all(
            const Color.fromARGB(255, 36, 129, 228),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: const Color.fromARGB(255, 36, 129, 228),
          ),
        ),
      ),
      home: LoginScreen(),
      routes: {
        '/preview': (context) => PreviewScreen(),
        '/receipt': (context) => ReceiptScreen(), // used both for preview-send and readonly viewing
        '/forgot': (context) => ForgotScreen(),
        '/create': (context) => CreateAccountScreen(),
        '/signature': (context) => SignatureScreen(),
        '/history': (context) => HistoryScreen(),
      },
    );
  }
}

// ------------------------ LOGIN SCREEN ------------------------

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}
class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  String errorMessage = '';

  void _login() {
    String username = usernameController.text.trim();
    String password = passwordController.text.trim();

    if (username == 'admin' && password == '1234') {
      Navigator.pushNamed(context, '/preview');
    } else {
      setState(() {
        errorMessage = 'Invalid username or password';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 219, 210, 210),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Card(
            color: const Color.fromARGB(255, 36, 129, 228),
            elevation: 8,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Welcome!',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color.fromARGB(255, 0, 0, 0),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Please sign in to continue',
                    style: TextStyle(
                      fontSize: 16,
                      color: Color.fromARGB(255, 0, 0, 0),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Username
                  TextField(
                    controller: usernameController,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.person),
                      labelText: 'Username',
                      filled: true,
                      fillColor: Colors.grey[200],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Password
                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.lock),
                      labelText: 'Password',
                      filled: true,
                      fillColor: Colors.grey[200],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  if (errorMessage.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      errorMessage,
                      style: const TextStyle(color: Color.fromARGB(255, 214, 17, 3)),
                    ),
                  ],

                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromARGB(255, 29, 176, 137),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _login,
                      child: const Text(
                        'Login',
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
                    ),
                  ),

                  TextButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/forgot');
                    },
                    child: const Text(
                      'Forgot Credentials?',
                      style: TextStyle(color: Color.fromARGB(255, 0, 0, 0)),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/create');
                    },
                    child: const Text(
                      'Create Account',
                      style: TextStyle(color: Colors.black),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------ FORGOT + CREATE ------------------------

class ForgotScreen extends StatefulWidget {
  @override
  _ForgotScreenState createState() => _ForgotScreenState();
}
class _ForgotScreenState extends State<ForgotScreen> {
  final TextEditingController contactController = TextEditingController();
  final TextEditingController otpController = TextEditingController();
  String generatedOtp = '';
  bool otpSent = false;

  void _sendOtp() {
    if (contactController.text.isEmpty) return;
    generatedOtp = (100000 + Random().nextInt(900000)).toString();
    print("OTP Sent to ${contactController.text}: $generatedOtp");
    setState(() => otpSent = true);
  }

  void _verifyOtp() {
    if (otpController.text.trim() == generatedOtp) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Verified"),
          content: const Text("OTP verification successful!"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text("OK"),
            )
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid OTP")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Forgot Credentials")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          if (!otpSent)
            TextField(
              controller: contactController,
              decoration: const InputDecoration(
                labelText: "Enter Email or Phone",
                border: OutlineInputBorder(),
              ),
            ),
          if (otpSent)
            TextField(
              controller: otpController,
              decoration: const InputDecoration(
                labelText: "Enter OTP",
                border: OutlineInputBorder(),
              ),
            ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: otpSent ? _verifyOtp : _sendOtp,
            child: Text(otpSent ? "Verify OTP" : "Send OTP"),
          ),
        ]),
      ),
    );
  }
}

class CreateAccountScreen extends StatefulWidget {
  @override
  _CreateAccountScreenState createState() => _CreateAccountScreenState();
}
class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmController = TextEditingController();
  String error = '';

  void _createAccount() {
    if (passwordController.text != confirmController.text) {
      setState(() => error = 'Passwords do not match');
      return;
    }
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Account Created"),
        content: const Text("You can now log in with your credentials."),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Create Account")),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          TextField(controller: usernameController, decoration: const InputDecoration(labelText: "Username")),
          const SizedBox(height: 16),
          TextField(controller: passwordController, obscureText: true, decoration: const InputDecoration(labelText: "Password")),
          const SizedBox(height: 16),
          TextField(controller: confirmController, obscureText: true, decoration: const InputDecoration(labelText: "Confirm Password")),
          if (error.isNotEmpty) Padding(padding: const EdgeInsets.all(8.0), child: Text(error, style: const TextStyle(color: Colors.red))),
          const SizedBox(height: 24),
          ElevatedButton(onPressed: _createAccount, child: const Text("Create Account")),
        ]),
      ),
    );
  }
}

// ------------------------ PREVIEW SCREEN (Receipt form) ------------------------

class PreviewScreen extends StatefulWidget {
  @override
  _PreviewScreenState createState() => _PreviewScreenState();
}
class _PreviewScreenState extends State<PreviewScreen> {
  String paymentType = '';
  final TextEditingController amountDueController = TextEditingController();
  final TextEditingController amountPaidController = TextEditingController();
  final TextEditingController receivedFromController = TextEditingController();
  final TextEditingController checkNumberController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  final TextEditingController amountController = TextEditingController();
  final TextEditingController amountWordsController = TextEditingController();
  final TextEditingController fromController = TextEditingController();
  final TextEditingController toController = TextEditingController();
  final TextEditingController forPaymentOfController = TextEditingController();

  double balance = 0.0;
  Uint8List? signatureData;

  @override
  void initState() {
    super.initState();
    amountDueController.addListener(_updateBalance);
    amountPaidController.addListener(_updateBalance);
    amountController.addListener(_updateAmountWords);
  }

  @override
  void dispose() {
    amountDueController.dispose();
    amountPaidController.dispose();
    receivedFromController.dispose();
    checkNumberController.dispose();
    dateController.dispose();
    amountController.dispose();
    amountWordsController.dispose();
    fromController.dispose();
    toController.dispose();
    forPaymentOfController.dispose();
    super.dispose();
  }

  void _updateBalance() {
    double due = double.tryParse(amountDueController.text) ?? 0.0;
    double paid = double.tryParse(amountPaidController.text) ?? 0.0;
    setState(() => balance = due - paid);
  }

  void _updateAmountWords() {
    double? value = double.tryParse(amountController.text);
    amountWordsController.text = value != null ? _numberToWords(value) : '';
  }

  String _numberToWords(double number) {
    int intPart = number.floor();
    int decimalPart = ((number - intPart) * 100).round();
    String words = _convertIntToWords(intPart) + ' dollars';
    if (decimalPart > 0) {
      words += ' and ${_convertIntToWords(decimalPart)} cents';
    }
    return words;
  }

  String _convertIntToWords(int number) {
    if (number == 0) return 'zero';
    final units = ['', 'one','two','three','four','five','six','seven','eight','nine'];
    final teens = ['ten','eleven','twelve','thirteen','fourteen','fifteen',
      'sixteen','seventeen','eighteen','nineteen'];
    final tens = ['', '', 'twenty','thirty','forty','fifty','sixty','seventy','eighty','ninety'];
    final scales = ['', 'thousand', 'million', 'billion'];

    List<String> parts = [];
    int scale = 0;

    while (number > 0) {
      int chunk = number % 1000;
      if (chunk != 0) {
        String chunkWords = '';
        if (chunk >= 100) {
          chunkWords += units[chunk ~/ 100] + ' hundred';
          if (chunk % 100 != 0) chunkWords += ' ';
        }
        int rem = chunk % 100;
        if (rem >= 10 && rem < 20) {
          chunkWords += teens[rem - 10];
        } else {
          if (rem >= 20) {
            chunkWords += tens[rem ~/ 10];
            if (rem % 10 != 0) chunkWords += ' ' + units[rem % 10];
          } else if (rem > 0) {
            chunkWords += units[rem];
          }
        }
        if (scales[scale].isNotEmpty) chunkWords += ' ' + scales[scale];
        parts.insert(0, chunkWords);
      }
      number ~/= 1000;
      scale++;
    }
    return parts.join(' ');
  }

  String _formatDate(DateTime date) =>
      '${date.month.toString().padLeft(2, '0')}/'
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.year}';

  void _selectDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => dateController.text = _formatDate(picked));
  }

  void _addSignature() async {
    final result = await Navigator.pushNamed(context, '/signature');
    if (result != null && result is Uint8List) {
      setState(() {
        signatureData = result;
      });
    }
  }

  void _submitDetails() {
    Navigator.pushNamed(
      context,
      '/receipt',
      arguments: {
        'date': dateController.text,
        'amount': amountController.text,
        'amountWords': amountWordsController.text,
        'receivedFrom': receivedFromController.text,
        'paymentType': paymentType,
        'checkNumber': checkNumberController.text,
        'amountDue': amountDueController.text,
        'amountPaid': amountPaidController.text,
        'balance': balance.toStringAsFixed(2),
        'forPaymentOf': forPaymentOfController.text,
        'from': fromController.text,
        'to': toController.text,
        'signature': signatureData != null ? base64Encode(signatureData!) : null,
        'readonly': false, // this is preview/send path
      },
    );
  }

  Widget _buildInput(String label,
      {TextEditingController? controller,
        bool readOnly = false,
        TextInputType type = TextInputType.text,
        VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: controller,
        readOnly: readOnly,
        onTap: onTap,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.grey.shade100,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Receipt Details'),
        backgroundColor: const Color.fromARGB(255, 36, 129, 228),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () {
              Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
            },
          ),
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'View History',
            onPressed: () {
              Navigator.pushNamed(context, '/history');
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _buildInput('Date (MM/DD/YYYY)', controller: dateController, readOnly: true, onTap: _selectDate),
          _buildInput('Amount (\$)', controller: amountController, type: TextInputType.number),
          _buildInput('Received From', controller: receivedFromController),
          _buildInput('Amount in Words', controller: amountWordsController, readOnly: true),
          const Divider(height: 30),
          _buildInput('For Payment Of', controller: forPaymentOfController),
          const SizedBox(height: 10),
          Text('Payment Type', style: Theme.of(context).textTheme.titleMedium),
          Wrap(
            spacing: 8,
            children: ['Check','Cash','Credit card','Money order']
                .map((type) => ChoiceChip(
              label: Text(type),
              selected: paymentType == type,
              onSelected: (_) => setState(() => paymentType = type),
            )).toList(),
          ),
          if (paymentType == 'Check')
            _buildInput('Check Number', controller: checkNumberController),
          const Divider(height: 30),
          Text('Payment Summary', style: Theme.of(context).textTheme.titleMedium),
          Card(
            elevation: 2,
            margin: const EdgeInsets.symmetric(vertical: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(children: [
                _buildInput('Amount Due', controller: amountDueController, type: TextInputType.number),
                _buildInput('Amount Paid', controller: amountPaidController, type: TextInputType.number),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text('Balance', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text('\$ ${balance.toStringAsFixed(2)}', style: const TextStyle(fontSize: 16)),
                  ]),
                ),
              ]),
            ),
          ),
          _buildInput('From', controller: fromController),
          _buildInput('To', controller: toController),
          if (signatureData != null) Padding(padding: const EdgeInsets.only(bottom: 12), child: Image.memory(signatureData!, height: 80)),
          TextButton.icon(icon: const Icon(Icons.draw), label: const Text('Add Signature'), onPressed: _addSignature),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _submitDetails,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                backgroundColor: const Color.fromARGB(255, 36, 129, 228),
              ),
              child: const Text('Submit', style: TextStyle(fontSize: 16)),
            ),
          ),
        ]),
      ),
    );
  }
}

// ------------------------ RECEIPT SCREEN (preview & readonly) ------------------------

class ReceiptScreen extends StatefulWidget {
  @override
  _ReceiptScreenState createState() => _ReceiptScreenState();
}
class _ReceiptScreenState extends State<ReceiptScreen> {
  bool sendEmail = false;
  bool sendPhone = false;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  Uint8List? signatureBytesFromArgs;
  bool readonly = false;
  Map<String, dynamic> args = {};

  // Helper to launch mail client
  Future<void> _launchEmail(String to, String subject, String body) async {
    final uri = Uri(
      scheme: 'mailto',
      path: to,
      query: 'subject=${Uri.encodeComponent(subject)}&body=${Uri.encodeComponent(body)}',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      throw 'No email client found.';
    }
  }

  // Helper to launch sms
  Future<void> _launchSms(String phone, String body) async {
    final uri = Uri(
      scheme: 'sms',
      path: phone,
      queryParameters: {'body': body},
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      throw 'No SMS client found.';
    }
  }

  Future<void> _sendReceipt() async {
    print("SEND RECEIPT CALLED. readonly = $readonly");

    try {
      // If readonly mode (viewing from history), do nothing sending
      if (readonly) return;

      // optional email
      if (sendEmail && emailController.text.isNotEmpty) {
        final subject = 'Receipt from ${args['from'] ?? ''}';
        final body = _buildBody(args);
        try {
          await _launchEmail(emailController.text.trim(), subject, body);
        } catch (e) {
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No email client found.')));
        }
      }

      // optional SMS
      if (sendPhone && phoneController.text.isNotEmpty) {
        final body = _buildBody(args);
        try {
          await _launchSms(phoneController.text.trim(), body);
        } catch (e) {
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No SMS client found.')));
        }
      }

      // Save to Firestore (only if not readonly)
      await FirebaseFirestore.instance.collection('receipts').add({
        'date': args['date'] ?? '',
        'amount': args['amount'] ?? '',
        'amountWords': args['amountWords'] ?? '',
        'receivedFrom': args['receivedFrom'] ?? '',
        'paymentType': args['paymentType'] ?? '',
        'checkNumber': args['checkNumber'] ?? '',
        'amountDue': args['amountDue'] ?? '',
        'amountPaid': args['amountPaid'] ?? '',
        'balance': args['balance'] ?? '',
        'forPaymentOf': args['forPaymentOf'] ?? '',
        'from': args['from'] ?? '',
        'to': args['to'] ?? '',
        'signature': args['signature'] ?? null,
        'timestamp': FieldValue.serverTimestamp(),
      });

      // show success dialog (AlertDialog), then navigate to Preview (new blank form)
      if (mounted) {
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: const Text('Success'),
            content: const Text('Receipt sent successfully!'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'),
              )
            ],
          ),
        );

        // after dialog closes, open new blank form (PreviewScreen)
        if (mounted) {
          Navigator.pushNamedAndRemoveUntil(context, '/preview', (route) => false);
        }
      }
    } catch (e) {
      debugPrint('Error sending receipt: $e');
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  String _buildBody(Map<String, dynamic> a) {
    return '''
Date: ${a['date'] ?? ''}
Amount: \$${a['amount'] ?? ''}
For: ${a['forPaymentOf'] ?? ''}
From: ${a['from'] ?? ''}
To: ${a['to'] ?? ''}
''';
  }

  // Delete the currently displayed receipt (only valid when opened from history and contains an id)
  Future<void> _deleteThisReceipt(String? docId) async {
    if (docId == null) return;
    try {
      await FirebaseFirestore.instance.collection('receipts').doc(docId).delete();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Receipt deleted')));
        Navigator.pop(context); // go back to history or wherever
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to delete: $e')));
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final passed = ModalRoute.of(context)?.settings.arguments;
    if (passed != null && passed is Map<String, dynamic>) {
      args = Map<String, dynamic>.from(passed);
      readonly = args['readonly'] == true;
      // load signature bytes if existing
      if (args.containsKey('signature') && args['signature'] != null && args['signature'] is String) {
        try {
          signatureBytesFromArgs = base64Decode(args['signature']);
        } catch (e) {
          signatureBytesFromArgs = null;
        }
      }
    } else {
      args = {};
      readonly = false;
    }
  }

  Widget _buildReadOnlyField(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        controller: TextEditingController(text: value),
        readOnly: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // If args empty, show message
    if (args.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Receipt Preview')),
        body: const Center(child: Text('No receipt data provided')),
      );
    }

    // If the receipt came from Firestore history and includes a docId, it may be passed by the history screen.
    // We support deletion if docId present
    final docId = args['__docId']; // history pushes doc id in this field

    return Scaffold(
      appBar: AppBar(
        title: const Text('Receipt Preview'),
        automaticallyImplyLeading: false,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(children: [
                _buildReadOnlyField('Date', args['date'] ?? ''),
                _buildReadOnlyField('Amount (\$)', args['amount'] ?? ''),
                _buildReadOnlyField('Amount in Words', args['amountWords'] ?? ''),
                _buildReadOnlyField('Received From', args['receivedFrom'] ?? ''),
                _buildReadOnlyField('For Payment of', args['forPaymentOf'] ?? ''),
              ]),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Table(
                border: TableBorder.all(color: Colors.grey.shade300),
                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                children: [
                  _buildTableRow('Amount Due', '\$ ${args['amountDue'] ?? ''}'),
                  _buildTableRow('Amount Paid', '\$ ${args['amountPaid'] ?? ''}'),
                  _buildTableRow('Balance', '\$ ${args['balance'] ?? ''}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(children: [
                _buildReadOnlyField('From', args['from'] ?? ''),
                _buildReadOnlyField('To', args['to'] ?? ''),
                if (signatureBytesFromArgs != null) ...[
                  const SizedBox(height: 12),
                  Align(alignment: Alignment.centerLeft, child: Text('Signature:', style: Theme.of(context).textTheme.titleMedium)),
                  const SizedBox(height: 8),
                  Image.memory(signatureBytesFromArgs!, height: 80),
                ],
              ]),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Send Receipt', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                CheckboxListTile(
                  title: const Text("Send via Email"),
                  value: sendEmail,
                  onChanged: readonly ? null : (val) => setState(() => sendEmail = val ?? false),
                ),
                if (sendEmail)
                  TextField(
                    controller: emailController,
                    decoration: InputDecoration(labelText: 'Email', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                    keyboardType: TextInputType.emailAddress,
                    enabled: !readonly,
                  ),
                const SizedBox(height: 8),
                CheckboxListTile(
                  title: const Text("Send via Phone"),
                  value: sendPhone,
                  onChanged: readonly ? null : (val) => setState(() => sendPhone = val ?? false),
                ),
                if (sendPhone)
                  TextField(
                    controller: phoneController,
                    decoration: InputDecoration(labelText: 'Phone Number', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                    keyboardType: TextInputType.phone,
                    enabled: !readonly,
                  ),
              ]),
            ),
          ),
          const SizedBox(height: 20),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            OutlinedButton.icon(icon: const Icon(Icons.arrow_back), label: const Text("Back"), onPressed: () => Navigator.pop(context)),
            if (readonly)
              Row(children: [
                ElevatedButton.icon(icon: const Icon(Icons.delete), label: const Text('Delete'), style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () async {
                  // delete the doc if docId available
                  final confirm = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
                    title: const Text('Delete Receipt'),
                    content: const Text('Are you sure you want to delete this receipt?'),
                    actions: [TextButton(onPressed: () => Navigator.pop(c,false), child: const Text('Cancel')), TextButton(onPressed: () => Navigator.pop(c,true), child: const Text('Delete'))],
                  ));
                  if (confirm == true) {
                    await _deleteThisReceipt(docId);
                  }
                }),
              ])
            else
              ElevatedButton.icon(icon: const Icon(Icons.send), label: const Text("Send"), style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.primary), onPressed: _sendReceipt),
          ]),
        ])),
      ),
    );
  }

  TableRow _buildTableRow(String label, String value) {
    return TableRow(children: [
      Padding(padding: const EdgeInsets.all(8.0), child: Text(label, style: Theme.of(context).textTheme.bodyLarge)),
      Padding(padding: const EdgeInsets.all(8.0), child: Text(value, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold))),
    ]);
  }
}

// ------------------------ SIGNATURE SCREEN ------------------------

class SignatureScreen extends StatefulWidget {
  @override
  _SignatureScreenState createState() => _SignatureScreenState();
}
class _SignatureScreenState extends State<SignatureScreen> {
  final SignatureController _controller = SignatureController(penStrokeWidth: 3, penColor: Colors.black);
  void _saveSignature() async {
    if (_controller.isNotEmpty) {
      Uint8List? data = await _controller.toPngBytes();
      Navigator.pop(context, data);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please provide a signature")));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Signature")),
      body: Column(children: [
        Expanded(child: Container(color: Colors.grey[200], child: Signature(controller: _controller, backgroundColor: Colors.white))),
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          TextButton(child: const Text("Clear"), onPressed: () => _controller.clear()),
          ElevatedButton(onPressed: _saveSignature, child: const Text("Done")),
        ]),
        const SizedBox(height: 16),
      ]),
    );
  }
}

// ------------------------ HISTORY SCREEN ------------------------

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}
class _HistoryScreenState extends State<HistoryScreen> {
  final CollectionReference receiptsRef = FirebaseFirestore.instance.collection('receipts');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Receipt History'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            tooltip: 'Clear All History',
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Clear All History"),
                  content: const Text("Are you sure you want to delete all receipts?"),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
                    TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Delete")),
                  ],
                ),
              );

              if (confirm == true) {
                try {
                  final snapshots = await receiptsRef.get();
                  final batch = FirebaseFirestore.instance.batch();
                  for (final doc in snapshots.docs) batch.delete(doc.reference);
                  await batch.commit();
                  if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("✅ All receipts deleted successfully!")));
                } catch (e) {
                  if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("❌ Failed to delete receipts: $e")));
                }
              }
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: receiptsRef.orderBy('timestamp', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError) return Center(child: Text("Error: ${snapshot.error}"));
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text("No receipts found."));

          final docs = snapshot.data!.docs;
          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: ListTile(
                  title: Text(data['receivedFrom'] ?? 'Unknown'),
                  subtitle: Text("Amount: ${data['amount'] ?? 'N/A'}"),
                  trailing: IconButton(icon: const Icon(Icons.delete), onPressed: () async {
                    final confirm = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
                      title: const Text('Delete Receipt'),
                      content: const Text('Are you sure you want to delete this receipt?'),
                      actions: [TextButton(onPressed: () => Navigator.pop(c,false), child: const Text('Cancel')), TextButton(onPressed: () => Navigator.pop(c,true), child: const Text('Delete'))],
                    ));
                    if (confirm == true) {
                      await receiptsRef.doc(doc.id).delete();
                      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Receipt deleted")));
                    }
                  }),
                  onTap: () {
                    // push to receipt preview in readonly mode; include doc id so deletion inside view works
                    final args = Map<String, dynamic>.from(data);
                    args['readonly'] = true;
                    args['__docId'] = doc.id;
                    Navigator.pushNamed(context, '/receipt', arguments: args);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
