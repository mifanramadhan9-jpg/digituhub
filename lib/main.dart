import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';



void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

/* ================= DATA ================= */



List<Map<String, dynamic>> produk = [
  {
    "nama": "Pupuk Urea",
    "harga": 100000,
    "stok": 100,
  },
  {
    "nama": "Pupuk NPK",
    "harga": 120000,
    "stok": 50,
  },
  {
    "nama": "Pupuk ZA",
    "harga": 90000,
    "stok": 75,
  },
];

List<Map<String, dynamic>> riwayat = [];

List<Map<String, dynamic>> keranjang = [];

Future<void> cetakLaporanPDF() async {

  final pdf = pw.Document();

  int pendapatan = riwayat.fold(
    0,
    (sum, item) =>
        sum + (item["total"] as int),
  );

  pdf.addPage(

    pw.Page(

      build: (context) {

        return pw.Column(

          crossAxisAlignment:
              pw.CrossAxisAlignment.start,

          children: [

            pw.Text(
              "LAPORAN PENJUALAN PUPUK",
              style: pw.TextStyle(
                fontSize: 24,
                fontWeight:
                    pw.FontWeight.bold,
              ),
            ),

            pw.SizedBox(height: 20),

            pw.Text(
              "Total Produk : ${produk.length}",
            ),

            pw.Text(
              "Total Transaksi : ${riwayat.length}",
            ),

            pw.Text(
              "Pendapatan : Rp $pendapatan",
            ),

            pw.SizedBox(height: 20),

            pw.Text(
              "Detail Produk",
              style: pw.TextStyle(
                fontWeight:
                    pw.FontWeight.bold,
              ),
            ),

            ...produk.map(
              (p) => pw.Text(
                p["nama"],
              ),
            ),

          ],

        );

      },

    ),

  );

  await Printing.layoutPdf(
    onLayout: (format) async =>
        pdf.save(),
  );

}

Future<void> saveData() async {

  final prefs =
      await SharedPreferences.getInstance();

  

  prefs.setString(
    "produk",
    jsonEncode(produk),
  );

  prefs.setString(
    "riwayat",
    jsonEncode(riwayat),
  );

  print("DATA BERHASIL DISIMPAN");
  print(jsonEncode(produk));

}

Future<void> loadData() async {

   produk.clear();

  final snapshot = await FirebaseFirestore.instance
      .collection("produk")
      .get();

  for (var doc in snapshot.docs) {

    produk.add({
      "id": doc.id,
      "nama": doc["nama"],
      "harga": doc["harga"],
      "stok": doc["stok"],
    });

  }

}
/* ================= APP ================= */

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const SplashPage(),
    );
  }
}

/* ================= SPLASH ================= */

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() =>
      _SplashPageState();
}

class _SplashPageState
    extends State<SplashPage> {

  @override
  void initState() {
    super.initState();

    Future.delayed(
      const Duration(seconds: 2),
      () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) =>
                const LoginPage(),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green,
      body: Center(
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: const [
            Icon(
              Icons.shopping_bag,
              size: 120,
              color: Colors.white,
            ),
            SizedBox(height: 20),
            Text(
              "PENJUALAN PUPUK",
              style: TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight:
                    FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/* ================= LOGIN ================= */

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() =>
      _LoginPageState();
}

class _LoginPageState
    extends State<LoginPage> {

  final username =
      TextEditingController();

  final password =
      TextEditingController();

void login() async {

  try {

    await FirebaseAuth.instance
        .signInWithEmailAndPassword(

      email: username.text.trim(),

      password: password.text.trim(),
    );

    ScaffoldMessenger.of(context)
        .showSnackBar(

      const SnackBar(
        content: Text("Login berhasil"),
      ),
    );

    // LOGIN ADMIN
    if (username.text.trim() ==
        "admin@gmail.com") {

      Navigator.pushReplacement(

        context,

        MaterialPageRoute(

          builder: (_) =>
              const AdminPage(),
        ),
      );

    } else {

      // LOGIN CUSTOMER
      Navigator.pushReplacement(

        context,

        MaterialPageRoute(

          builder: (_) =>
              const CustomerPage(),
        ),
      );
    }

  } on FirebaseAuthException catch (e) {

    ScaffoldMessenger.of(context)
        .showSnackBar(

      SnackBar(
    
        backgroundColor:
            Colors.red,

        content: Text(

          e.message ??
              "Login gagal",

          style: const TextStyle(
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          Colors.green[100],
      body: Center(
        child: Container(
          width: 350,
          padding:
              const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius:
                BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize:
                MainAxisSize.min,
            children: [
              const Icon(
                Icons.account_circle,
                size: 100,
                color: Colors.green,
              ),
              const SizedBox(height: 20),
              const Text(
                "LOGIN PUSRI",
                style: TextStyle(
                  fontSize: 30,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),
              const SizedBox(height: 30),
              TextField(
                controller: username,
                decoration:
                    const InputDecoration(
                  labelText:
                      "Email",
                  border:
                      OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: password,
                obscureText: true,
                decoration:
                    const InputDecoration(
                  labelText:
                      "Password",
                  border:
                      OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: login,
                  style:
                      ElevatedButton.styleFrom(
                    backgroundColor:
                        Colors.green,
                  ),
                  child:
                      const Text("LOGIN"),
                ),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const RegisterPage(),
                    ),
                  );
                },
                child: const Text(
                  "Daftar Customer",
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/* ================= REGISTER ================= */

class RegisterPage extends StatefulWidget {

  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() =>
      _RegisterPageState();
}

class _RegisterPageState
    extends State<RegisterPage> {

  final username =
      TextEditingController();

  final password =
      TextEditingController();

  void register() async {

    if (username.text.isEmpty ||
        password.text.isEmpty) {

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            "Isi semua data",
          ),
        ),
      );

      return;
    }

    try {

      await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: username.text.trim(),
        password: password.text.trim(),
      );

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            "Register berhasil",
          ),
        ),
      );

      Navigator.pop(context);

    } on FirebaseAuthException catch (e) {

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          backgroundColor: const Color.fromARGB(255, 102, 159, 99),
          content: Text(
            e.message ??
                "Register gagal",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor:
          const Color.fromARGB(156, 80, 211, 54),

      body: Center(

        child: Container(

          width: 400,

          padding:
              const EdgeInsets.all(30),

          decoration: BoxDecoration(

            color: Colors.white,

            borderRadius:
                BorderRadius.circular(10),

            boxShadow: const [

              BoxShadow(
                color: Colors.black26,
                blurRadius: 10,
              ),
            ],
          ),

          child: Column(

            mainAxisSize:
                MainAxisSize.min,

            children: [

              const Align(

                alignment:
                    Alignment.centerLeft,

                child: Text(

                  "Daftar",

                  style: TextStyle(
                    fontSize: 32,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(
                height: 30,
              ),

              TextField(

                controller: username,

                decoration:
                    const InputDecoration(

                  hintText: "Email",

                  border:
                      OutlineInputBorder(),
                ),
              ),

              const SizedBox(
                height: 20,
              ),

              TextField(

                controller: password,

                obscureText: true,

                decoration:
                    const InputDecoration(

                  hintText: "Password",

                  border:
                      OutlineInputBorder(),
                ),
              ),

              const SizedBox(
                height: 20,
              ),

              SizedBox(

                width: double.infinity,

                height: 50,

                child: ElevatedButton(

                  onPressed: register,

                  style:
                      ElevatedButton.styleFrom(

                    backgroundColor:
                        const Color.fromARGB(255, 15, 15, 245),
                  ),

                  child: const Text(

                    "BERIKUTNYA",

                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(
                height: 30,
              ),

              Row(

                children: const [

                  Expanded(
                    child: Divider(),
                  ),

                  Padding(

                    padding:
                        EdgeInsets.symmetric(
                      horizontal: 10,
                    ),

                    child: Text(
                      "ATAU",
                    ),
                  ),

                  Expanded(
                    child: Divider(),
                  ),
                ],
              ),

              const SizedBox(
                height: 20,
              ),

              Row(

                children: [

                  Expanded(

                    child:
                        OutlinedButton.icon(

                      onPressed: () {},

                      
                      label: const Text(
                        "Nomor telepon",
                      ),
                    ),
                  ),

                  const SizedBox(
                    width: 10,
                  ),

                  Expanded(

                    child:
                        OutlinedButton.icon(

                      onPressed: () {},

                      icon: const Icon(
                        Icons.g_mobiledata,
                        color: Colors.red,
                      ),

                      label: const Text(
                        "Google",
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(
                height: 20,
              ),

              Row(

                mainAxisAlignment:
                    MainAxisAlignment.center,

                children: const [

                  Text(
                    "Punya akun? ",
                  ),

                  Text(

                    "Log In",

                    style: TextStyle(
                      color:
                          Color.fromARGB(255, 18, 244, 1),
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}




/* ================= ADMIN ================= */

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() =>
      _AdminPageState();
}

class _AdminPageState
    extends State<AdminPage> {

  TextEditingController cariController =
      TextEditingController();

  String cari = "";

  int currentIndex = 0;

  @override
  void initState() {
    super.initState();
    initData();
  }


  Future<void> initData() async {
    await loadData();
    setState(() {});
  }




  void logout() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) =>
            const LoginPage(),
      ),
    );
  }


 Future<void> tambahProduk() async {


  final nama = TextEditingController();
  final harga = TextEditingController();
  final stok = TextEditingController();

  showDialog(
    context: context,
    builder: (_) {
      return AlertDialog(
        title: const Text("Tambah Produk"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            TextField(
              controller: nama,
              decoration: const InputDecoration(
                labelText: "Nama Produk",
              ),
            ),

            TextField(
              controller: harga,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Harga",
              ),
            ),

            TextField(
              controller: stok,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Stok",
              ),
            ),

          ],
        ),

        actions: [

          ElevatedButton(

            onPressed: () async {

            await FirebaseFirestore.instance
              .collection("produk")
              .add({
              "nama": nama.text,
              "harga": int.parse(harga.text),
              "stok": int.parse(stok.text),
            });

            await loadData();

            setState(() {});

            Navigator.pop(context);

          },

            child: const Text("Tambah"),

          ),

        ],
      );
    },
  );
}
  Future<void> hapusProduk(int index) async {

  await FirebaseFirestore.instance
      .collection("produk")
      .doc(produk[index]["id"])
      .delete();

  await loadData();

  setState(() {});
}
void editProduk(int index) {

  final namaController =
      TextEditingController(
    text: produk[index]["nama"],
  );

  final hargaController =
      TextEditingController(
    text: produk[index]["harga"]
        .toString(),
  );

  final stokController =
      TextEditingController(
    text: produk[index]["stok"]
        .toString(),
  );

  showDialog(
    context: context,
    builder: (_) {

      return AlertDialog(

        title: const Text(
          "Edit Produk",
        ),

        content: Column(
          mainAxisSize:
              MainAxisSize.min,
          children: [

            TextField(
              controller:
                  namaController,
              decoration:
                  const InputDecoration(


                labelText:
                    "Nama Produk",
              ),
            ),

            TextField(
              controller:
                  hargaController,
              keyboardType:
                  TextInputType.number,
              decoration:
                  const InputDecoration(
                labelText:
                    "Harga",
              ),
            ),

            TextField(
              controller:
                  stokController,
              keyboardType:
                  TextInputType.number,
              decoration:
                  const InputDecoration(
                labelText:
                    "Stok",
              ),
            ),

          ],
        ),

        actions: [

          ElevatedButton(

            onPressed: () async {

              await FirebaseFirestore.instance
              .collection("produk")
              .doc(produk[index]["id"])
               .update({

              "nama": namaController.text,

               "harga": int.parse(
                 hargaController.text),

                   "stok": int.parse(
                       stokController.text),

                    });

                    await loadData();

                    setState(() {});

                    Navigator.pop(context);
                     },

            child:
                const Text("Simpan"),

          ),

        ],

      );

    },
  );

}
@override
Widget build(BuildContext context) {
  final int totalProduk = produk.length;

  final int totalPesanan = riwayat.length;

  final int totalTransaksi = riwayat.fold(
    0,
    (sum, item) => sum + ((item["total"] ?? 0) as int),
  );

  final int totalPelanggan = 1;

  return Scaffold(
    backgroundColor: const Color(0xFFF5F7F5),

    // ================= APP BAR =================
    appBar: AppBar(
      backgroundColor: Colors.white,
      foregroundColor: Colors.black,
      elevation: 0,

      title: const Text(
        "Admin Panel",
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),

      actions: [
        IconButton(
          onPressed: tambahProduk,
          icon: const Icon(Icons.add),
          tooltip: "Tambah Produk",
        ),

        IconButton(
          onPressed: logout,
          icon: const Icon(Icons.logout),
          tooltip: "Logout",
        ),
      ],
    ),

// ================= BODY =================
body: currentIndex == 0
    ? SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius:
                    BorderRadius.circular(20),
              ),
              child: const Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    "Selamat Datang, Admin",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    "Kelola aplikasi penjualan pupuk",
                    style: TextStyle(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              "Ringkasan",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Row(
              children: [

                Expanded(
                  child: Card(
                    child: Padding(
                      padding:
                          const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [

                          const Icon(
                            Icons.inventory_2,
                            color: Colors.green,
                            size: 30,
                          ),

                          const SizedBox(height: 8),

                          Text(
                            "$totalProduk",
                            style:
                                const TextStyle(
                              fontSize: 24,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),

                          const Text(
                            "Total Produk",
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Card(
                    child: Padding(
                      padding:
                          const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [

                          const Icon(
                            Icons.shopping_bag,
                            color: Colors.green,
                            size: 30,
                          ),

                          const SizedBox(height: 8),

                          Text(
                            "$totalPesanan",
                            style:
                                const TextStyle(
                              fontSize: 24,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),

                          const Text(
                            "Total Pesanan",
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            Row(
              children: [

                Expanded(
                  child: Card(
                    child: Padding(
                      padding:
                          const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [

                          const Icon(
                            Icons.people,
                            color: Colors.green,
                            size: 30,
                          ),

                          const SizedBox(height: 8),

                          Text(
                            "$totalPelanggan",
                            style:
                                const TextStyle(
                              fontSize: 24,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),

                          const Text(
                            "Pelanggan",
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Card(
                    child: Padding(
                      padding:
                          const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [

                          const Icon(
                            Icons.payments,
                            color: Colors.green,
                            size: 30,
                          ),

                          const SizedBox(height: 8),

                          Text(
                            "Rp $totalTransaksi",
                            style:
                                const TextStyle(
                              fontSize: 18,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),

                          const Text(
                            "Total Transaksi",
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      )

    // ================= PRODUK =================
    : currentIndex == 1
        ? Column(
            children: [

              Padding(
                padding:
                    const EdgeInsets.all(12),
                child: TextField(
                  controller:
                      cariController,
                  onChanged: (value) {
                    setState(() {
                      cari = value;
                    });
                  },
                  decoration:
                      InputDecoration(
                    hintText:
                        "Cari Produk...",
                    prefixIcon:
                        const Icon(
                      Icons.search,
                    ),
                    border:
                        OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(
                        15,
                      ),
                    ),
                  ),
                ),
              ),

              Expanded(
                child: ListView.builder(
                  itemCount: produk
                      .where((item) =>
                          item["nama"]
                              .toString()
                              .toLowerCase()
                              .contains(
                                cari.toLowerCase(),
                              ))
                      .length,

                  itemBuilder:
                      (context, index) {

                    final produkFilter =
                        produk
                            .where(
                              (item) =>
                                  item["nama"]
                                      .toString()
                                      .toLowerCase()
                                      .contains(
                                        cari
                                            .toLowerCase(),
                                      ),
                            )
                            .toList();

                    final item =
                        produkFilter[index];

                    final originalIndex =
                        produk.indexOf(item);

                    return Card(
                      margin:
                          const EdgeInsets
                              .symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),

                      child: ListTile(

                        leading:
                            const Icon(
                          Icons.inventory_2,
                          color:
                              Colors.green,
                        ),

                        title: Text(
                          item["nama"]
                              .toString(),
                        ),

                        subtitle: Text(
                          "Harga : Rp ${item["harga"]}\n"
                          "Stok : ${item["stok"]}",
                        ),

                        trailing: Row(
                          mainAxisSize:
                              MainAxisSize.min,
                          children: [

                            IconButton(
                              onPressed: () {
                                editProduk(
                                  originalIndex,
                                );
                              },
                              icon:
                                  const Icon(
                                Icons.edit,
                                color:
                                    Colors.orange,
                              ),
                            ),

                            IconButton(
                              onPressed: () {
                                hapusProduk(
                                  originalIndex,
                                );
                              },
                              icon:
                                  const Icon(
                                Icons.delete,
                                color:
                                    Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          )

    // ================= PESANAN =================
    : currentIndex == 2
        ? const AdminTransaksiPage()

    // ================= AKUN =================
    : Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment:
                MainAxisAlignment.center,
            children: [

              Container(
                padding:
                    const EdgeInsets.all(5),
                decoration:
                    BoxDecoration(
                  shape:
                      BoxShape.circle,
                  border:
                      Border.all(
                    color:
                        Colors.green,
                    width: 4,
                  ),
                ),
                child:
                    const CircleAvatar(
                  radius: 55,
                  backgroundColor:
                      Colors.green,
                  child: Icon(
                    Icons.person,
                    size: 70,
                    color:
                        Colors.white,
                  ),
                ),
              ),

              const SizedBox(
                height: 20,
              ),

              const Text(
                "AKUN ADMIN",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(
                height: 10,
              ),

              Text(
                FirebaseAuth
                        .instance
                        .currentUser
                        ?.email ??
                    "Tidak ada email",
                style:
                    const TextStyle(
                  fontSize: 16,
                  color:
                      Colors.grey,
                ),
              ),

              const SizedBox(
                height: 30,
              ),

              SizedBox(
                width: 220,
                height: 50,
                child:
                    ElevatedButton.icon(
                  onPressed: logout,
                  icon: const Icon(
                    Icons.logout,
                  ),
                  label: const Text(
                    "LOGOUT",
                  ),
                  style:
                      ElevatedButton
                          .styleFrom(
                    backgroundColor:
                        Colors.red,
                    foregroundColor:
                        Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    // ================= BOTTOM NAVIGATION =================
    bottomNavigationBar:
        BottomNavigationBar(
      currentIndex: currentIndex,

      type:
          BottomNavigationBarType.fixed,

      selectedItemColor:
          Colors.green,

      unselectedItemColor:
          Colors.grey,

      onTap: (index) {
        setState(() {
          currentIndex = index;
        });
      },

      items: const [

        BottomNavigationBarItem(
          icon: Icon(
            Icons.dashboard_outlined,
          ),
          activeIcon: Icon(
            Icons.dashboard,
          ),
          label: "Dashboard",
        ),

        BottomNavigationBarItem(
          icon: Icon(
            Icons.inventory_2_outlined,
          ),
          activeIcon: Icon(
            Icons.inventory_2,
          ),
          label: "Produk",
        ),

        BottomNavigationBarItem(
          icon: Icon(
            Icons.receipt_long_outlined,
          ),
          activeIcon: Icon(
            Icons.receipt_long,
          ),
          label: "Pesanan",
        ),

        BottomNavigationBarItem(
          icon: Icon(
            Icons.person_outline,
          ),
          activeIcon: Icon(
            Icons.person,
          ),
          label: "Akun",
        ),
      ],
    ),
  );
}
    }
            
/* ================= CUSTOMER ================= */

class CustomerPage
    extends StatefulWidget {

  const CustomerPage({super.key});

  @override
  State<CustomerPage> createState() =>
      _CustomerPageState();
}

class _CustomerPageState
    extends State<CustomerPage> {

  int currentIndex = 0;

  void beliProduk(int index) {

    final jumlah =
        TextEditingController();

    String metode = "Cash";

    showDialog(
      context: context,
      builder: (_) {

        return StatefulBuilder(

          builder:
              (context, setStateDialog) {

            return AlertDialog(

              title: Text(
                "Beli ${produk[index]["nama"]}",
              ),

              content: Column(

                mainAxisSize:
                    MainAxisSize.min,

                children: [

                  TextField(

                    controller:
                        jumlah,

                    keyboardType:
                        TextInputType.number,

                    decoration:
                        const InputDecoration(
                      labelText:
                          "Jumlah",
                    ),
                  ),

                  const SizedBox(
                    height: 20,
                  ),

                  DropdownButton<String>(

                    value: metode,

                    isExpanded: true,

                    items: const [

                      DropdownMenuItem(
                        value: "Cash",
                        child:
                            Text("Cash"),
                      ),

                      DropdownMenuItem(
                        value: "Dana",
                        child:
                            Text("Dana"),
                      ),

                      DropdownMenuItem(
                        value: "GoPay",
                        child:
                            Text("GoPay"),
                      ),

                      DropdownMenuItem(
                        value: "Bank",
                        child:
                            Text("Bank"),
                      ),
                    ],

                    onChanged: (value) {

                      setStateDialog(() {

                        metode = value!;
                      });
                    },
                  ),
                ],
              ),

              actions: [

                ElevatedButton(

                  onPressed: () async {

                    int qty =
                        int.tryParse(
                              jumlah.text,
                            ) ??
                            0;

                    if (qty <= 0) {
                      return;
                    }

                    if (qty >
                        produk[index]["stok"]) {

                      ScaffoldMessenger.of(
                              context)
                          .showSnackBar(

                        const SnackBar(
                          content: Text(
                            "Stok tidak cukup",
                          ),
                        ),
                      );

                    } else {

                      int total =
                          qty *
                          (produk[index]["harga"] as int);

                      await FirebaseFirestore.instance
                          .collection("transaksi")
                          .add({

                        "nama": produk[index]["nama"],

                        "jumlah": qty,

                        "total": total,

                        "metode": metode,

                        "status": "Menunggu Pembayaran",

                        "tanggal": Timestamp.now(),

                      });

                      await FirebaseFirestore.instance
                      .collection("produk")
                      .doc(produk[index]["id"])
                      .update({

                       "stok": produk[index]["stok"] - qty,

                       });

                      await loadData();

                      setState(() {});

                      Navigator.pop(context);

                      ScaffoldMessenger.of(
                              context)
                          .showSnackBar(

                        const SnackBar(

                          content: Text(
                            "Silakan melakukan pembayaran",
                          ),
                        ),
                      );
                    }
                  },


                  child:
                      const Text("Bayar"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void logout() {

    Navigator.pushReplacement(

      context,

      MaterialPageRoute(

        builder: (_) =>
            const LoginPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    final pages = [

  /* ================= BERANDA ================= */

  Column(
    children: [

      // SEARCH BAR
      Padding(
        padding: const EdgeInsets.fromLTRB(
          16,
          15,
          16,
          10,
        ),

        child: TextField(
          decoration: InputDecoration(
            hintText: "Cari pupuk...",

            prefixIcon: const Icon(
              Icons.search,
              color: Colors.green,
            ),

            filled: true,
            fillColor: Colors.white,

            border: OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(14),

              borderSide: BorderSide.none,
            ),
          ),
        ),
      ),

      // PRODUK
      Expanded(
        child: GridView.builder(

          padding:
              const EdgeInsets.all(16),

          gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(

            crossAxisCount: 2,

            crossAxisSpacing: 12,

            mainAxisSpacing: 12,

            childAspectRatio: 0.68,
          ),

          itemCount: produk.length,

          itemBuilder: (context, index) {

            final item =
                produk[index];

            return Card(

              elevation: 2,

              shape:
                  RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(16),
              ),

              child: Padding(

                padding:
                    const EdgeInsets.all(10),

                child: Column(

                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [

                    Expanded(

                      child: Container(

                        width:
                            double.infinity,

                        decoration:
                            BoxDecoration(

                          color:
                              const Color(
                            0xFFE8F8EE,
                          ),

                          borderRadius:
                              BorderRadius.circular(
                            12,
                          ),
                        ),

                        child:
                            const Icon(

                          Icons.agriculture,

                          size: 55,

                          color:
                              Colors.green,
                        ),
                      ),
                    ),

                    const SizedBox(
                      height: 8,
                    ),

                    Text(

                      item["nama"].toString(),

                      maxLines: 1,

                      overflow:
                          TextOverflow.ellipsis,

                      style:
                          const TextStyle(

                        fontSize: 14,

                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    const SizedBox(
                      height: 3,
                    ),

                    Text(

                      "Stok: ${item["stok"]}",

                      style:
                          const TextStyle(

                        fontSize: 11,

                        color:
                            Colors.grey,
                      ),
                    ),

                    const SizedBox(
                      height: 3,
                    ),

                    Text(

                      "Rp ${item["harga"]}",

                      style:
                          const TextStyle(

                        fontSize: 15,

                        fontWeight:
                            FontWeight.bold,

                        color:
                            Colors.green,
                      ),
                    ),

                    const SizedBox(
                      height: 8,
                    ),

                    SizedBox(

                      width:
                          double.infinity,

                      height: 34,

                      child:
                          ElevatedButton(

                        onPressed: () {

                          setState(() {

                            keranjang.add({

                              "nama":
                                  item["nama"],

                              "harga":
                                  item["harga"],

                              "jumlah": 1,
                            });
                          });

                          ScaffoldMessenger
                              .of(context)
                              .showSnackBar(

                            const SnackBar(

                              content:
                                  Text(
                                "Produk masuk keranjang",
                              ),
                            ),
                          );
                        },

                        style:
                            ElevatedButton.styleFrom(

                          backgroundColor:
                              Colors.green,

                          foregroundColor:
                              Colors.white,

                          shape:
                              RoundedRectangleBorder(

                            borderRadius:
                                BorderRadius.circular(
                              9,
                            ),
                          ),
                        ),

                        child:
                            const Text(

                          "+ Keranjang",

                          style:
                              TextStyle(

                            fontSize: 11,

                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(
                      height: 5,
                    ),

                    SizedBox(

                      width:
                          double.infinity,

                      height: 32,

                      child:
                          OutlinedButton(

                        onPressed: () {

                          beliProduk(index);
                        },

                        style:
                            OutlinedButton.styleFrom(

                          foregroundColor:
                              Colors.green,

                          side:
                              const BorderSide(
                            color:
                                Colors.green,
                          ),

                          shape:
                              RoundedRectangleBorder(

                            borderRadius:
                                BorderRadius.circular(
                              9,
                            ),
                          ),
                        ),

                        child:
                            const Text(

                          "Beli Sekarang",

                          style:
                              TextStyle(

                            fontSize: 11,

                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    ],
  ),

  /* ================= KERANJANG ================= */

  const KeranjangPage(),

  /* ================= NOTIFIKASI ================= */

  const Center(

    child: Text(

      "NOTIFIKASI",

      style: TextStyle(

        fontSize: 25,

        fontWeight:
            FontWeight.bold,

        color:
            Colors.green,
      ),
    ),
  ),

  /* ================= RIWAYAT ================= */

  const RiwayatPage(),

  /* ================= AKUN ================= */

  Center(

    child:
        SingleChildScrollView(

      child: Column(

        mainAxisAlignment:
            MainAxisAlignment.center,

        children: [

          Container(

            padding:
                const EdgeInsets.all(5),

            decoration:
                BoxDecoration(

              shape:
                  BoxShape.circle,

              border:
                  Border.all(

                color:
                    Colors.green,

                width: 4,
              ),
            ),

            child:
                const CircleAvatar(

              radius: 55,

              backgroundColor:
                  Colors.green,

              child: Icon(

                Icons.person,

                size: 70,

                color:
                    Colors.white,
              ),
            ),
          ),

          const SizedBox(
            height: 20,
          ),

          const Text(

            "AKUN SAYA",

            style:
                TextStyle(

              fontSize: 30,

              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(
            height: 10,
          ),

          Text(

            FirebaseAuth
                    .instance
                    .currentUser
                    ?.email ??
                "Tidak ada email",

            style:
                const TextStyle(

              fontSize: 18,

              color:
                  Colors.grey,
            ),
          ),

          const SizedBox(
            height: 30,
          ),

          Container(

            margin:
                const EdgeInsets.symmetric(
              horizontal: 30,
            ),

            padding:
                const EdgeInsets.all(20),

            decoration:
                BoxDecoration(

              color:
                  Colors.white,

              borderRadius:
                  BorderRadius.circular(
                20,
              ),

              boxShadow: const [

                BoxShadow(

                  color:
                      Colors.black12,

                  blurRadius:
                      10,
                ),
              ],
            ),

            child:
                Column(

              children: [

                ListTile(

                  leading:
                      const Icon(

                    Icons.security,

                    color:
                        Colors.green,
                  ),

                  title:
                      const Text(
                    "Keamanan & Akun",
                  ),

                  subtitle:
                      const Text(
                    "Firebase Authentication",
                  ),

                  trailing:
                      const Icon(
                    Icons.arrow_forward_ios,
                    size: 18,
                  ),

                  onTap: () {

                    ScaffoldMessenger
                        .of(context)
                        .showSnackBar(

                      const SnackBar(

                        content:
                            Text(
                          "Menu Keamanan",
                        ),
                      ),
                    );
                  },
                ),

                const Divider(),

                ListTile(

                  leading:
                      const Icon(

                    Icons.location_on,

                    color:
                        Colors.orange,
                  ),

                  title:
                      const Text(
                    "Alamat Saya",
                  ),

                  subtitle:
                      const Text(
                    "Isi alamat & nomor HP",
                  ),

                  trailing:
                      const Icon(

                    Icons.arrow_forward_ios,

                    size: 18,
                  ),

                  onTap: () {

                    Navigator.push(

                      context,

                      MaterialPageRoute(

                        builder: (_) =>
                            const AlamatPage(),
                      ),
                    );
                  },
                ),

                const Divider(),

                ListTile(

                  leading:
                      const Icon(

                    Icons.info,

                    color:
                        Colors.blue,
                  ),

                  title:
                      const Text(
                    "Informasi",
                  ),

                  subtitle:
                      const Text(
                    "Tentang aplikasi",
                  ),

                  trailing:
                      const Icon(

                    Icons.arrow_forward_ios,

                    size: 18,
                  ),

                  onTap: () {

                    showAboutDialog(

                      context:
                          context,

                      applicationName:
                          "PUSRI APP",

                      applicationVersion:
                          "1.0.0",

                      children: const [

                        Text(
                          "Aplikasi penjualan pupuk berbasis Flutter & Firebase.",
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(
            height: 40,
          ),

          SizedBox(

            width: 220,

            height: 55,

            child:
                ElevatedButton.icon(

              onPressed:
                  logout,

              style:
                  ElevatedButton.styleFrom(

                backgroundColor:
                    Colors.red,

                shape:
                    RoundedRectangleBorder(

                  borderRadius:
                      BorderRadius.circular(
                    15,
                  ),
                ),
              ),

              icon:
                  const Icon(

                Icons.logout,

                color:
                    Colors.white,
              ),

              label:
                  const Text(

                "LOGOUT",

                style:
                    TextStyle(

                  color:
                      Colors.white,

                  fontSize:
                      18,

                  fontWeight:
                      FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  ),
];

return Scaffold(

  appBar: AppBar(

    title: const Text(
      "Customer PUSRI",
    ),

    backgroundColor:
        Colors.green,
      ),

        body: pages[currentIndex],

        bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        type: BottomNavigationBarType.fixed,

        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,

        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: "Beranda",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart_outlined),
            activeIcon: Icon(Icons.shopping_cart),
            label: "Keranjang",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.notifications_none),
            activeIcon: Icon(Icons.notifications),
            label: "Notifikasi",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            activeIcon: Icon(Icons.receipt_long),
            label: "Riwayat",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: "Akun",
          ),
        ],
      ),
    );
  }
}

/* ================= RIWAYAT ================= */

class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});

  @override
  State<RiwayatPage> createState() =>
      _RiwayatPageState();
}

class _RiwayatPageState
    extends State<RiwayatPage> {

  List<Map<String, dynamic>> riwayat = [];

  @override
  void initState() {
    super.initState();
    loadRiwayat();
  }

  Future<void> loadRiwayat() async {

    riwayat.clear();

    final snapshot = await FirebaseFirestore.instance
        .collection("transaksi")
        .orderBy("tanggal", descending: true)
        .get();

    for (var doc in snapshot.docs) {

      riwayat.add({

        "id": doc.id,

        "nama": doc["nama"],

        "jumlah": doc["jumlah"],

        "total": doc["total"],

        "metode": doc["metode"],

        "status": doc["status"],

      });

    }

    setState(() {});

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Riwayat"),
        backgroundColor: Colors.green,
      ),

      body: riwayat.isEmpty

          ? const Center(
              child: Text("Belum ada transaksi"),
            )

          : ListView.builder(

              itemCount: riwayat.length,

              itemBuilder: (_, index) {

                return Card(

                  margin: const EdgeInsets.all(10),

                  child: ListTile(

                    leading: const Icon(
                      Icons.receipt,
                      color: Colors.green,
                    ),

                    title: Text(
                      riwayat[index]["nama"],
                    ),

                    subtitle: Text(

                      "Jumlah : ${riwayat[index]["jumlah"]}\n"
                      "Total : Rp ${riwayat[index]["total"]}\n"
                      "Metode : ${riwayat[index]["metode"]}\n"
                      "Status : ${riwayat[index]["status"]}",

                    ),

                  ),

                );

              },

            ),

    );

  }
}

/* ================= ADMIN RIWAYAT ================= */

class AdminRiwayatPage
    extends StatelessWidget {

  const AdminRiwayatPage({super.key});

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(

        title:
            const Text(
          "Detail Transaksi",
        ),

        backgroundColor:
            Colors.green,

      ),

      body: riwayat.isEmpty

          ? const Center(
              child: Text(
                "Belum ada transaksi",
              ),
            )

          : ListView.builder(

              itemCount:
                  riwayat.length,

              itemBuilder:
                  (_, index) {

                return Card(

                  margin:
                      const EdgeInsets.all(
                          10),

                  child: ListTile(

                    leading: const Icon(
                      Icons.receipt,
                      color:
                          Colors.green,
                    ),

                    title: Text(
                      riwayat[index]
                          ["nama"],
                    ),

                    subtitle: Text(
                      "Jumlah : ${riwayat[index]["jumlah"]}\n"
                      "Total : Rp ${riwayat[index]["total"]}\n"
                      "Metode : ${riwayat[index]["metode"]}\n"
                      "Status : ${riwayat[index]["status"] ?? "Lunas"}",
                    ),

                  ),

                );
              },
            ),

    );

  }

}
/* ================= KERANJANG ================= */

class KeranjangPage
    extends StatefulWidget {

  const KeranjangPage({super.key});

  @override
  State<KeranjangPage> createState() =>
      _KeranjangPageState();

}

class _KeranjangPageState
    extends State<KeranjangPage> {

  @override
  Widget build(BuildContext context) {

    int total = 0;

    for (var item in keranjang) {

   total +=
    (item["harga"] as int) *
    (item["jumlah"] as int);

    }

    return Scaffold(

      appBar: AppBar(

        title:
            const Text(
          "Keranjang",
        ),

        backgroundColor:
            Colors.green,

      ),

      body: keranjang.isEmpty

          ? const Center(
              child: Text(
                "Keranjang kosong",
              ),
            )

          : Column(

              children: [

                Expanded(

                  child: ListView.builder(

                    itemCount:
                        keranjang.length,

                    itemBuilder:
                        (_, index) {

                      return Card(

                        margin:
                            const EdgeInsets.all(
                                10),

                        child: ListTile(

                          leading: const Icon(
                            Icons.shopping_cart,
                            color:
                                Colors.green,
                          ),

                          title: Text(
                            keranjang[index]
                                ["nama"],
                          ),

                          subtitle: Text(
                            "Harga : Rp ${keranjang[index]["harga"]}\n"
                            "Jumlah : ${keranjang[index]["jumlah"]}",
                          ),

                          trailing:
                              IconButton(

                            onPressed: () {

                              setState(() {

                                keranjang
                                    .removeAt(
                                        index);

                              });

                            },

                            icon: const Icon(
                              Icons.delete,
                              color:
                                  Colors.red,
                            ),

                          ),

                        ),

                      );

                    },

                  ),

                ),

                Container(

                  padding:
                      const EdgeInsets.all(
                          20),

                  child: Column(

                    children: [

                      Text(

                        "Total : Rp $total",

                        style:
                            const TextStyle(
                          fontSize: 20,
                          fontWeight:
                              FontWeight.bold,
                        ),

                      ),

                      const SizedBox(
                          height: 20),

                      SizedBox(

                        width:
                            double.infinity,

                        height: 50,

                        child:
                            ElevatedButton(

                          style:
                              ElevatedButton.styleFrom(
                            backgroundColor:
                                Colors.green,
                          ),

                          onPressed: () {

                         Navigator.push(
                           context,
                            MaterialPageRoute(
                              builder: (_) =>
                               const CheckoutPage(),
                                   ),
                                 );

                             },


                          child: const Text(
                            "Checkout",
                          ),

                        ),

                      ),

                    ],

                  ),

                ),

              ],

            ),

    );

  }

    }



class AlamatPage extends StatefulWidget {

  const AlamatPage({super.key});

  @override
  State<AlamatPage> createState() =>
      _AlamatPageState();
}

class _AlamatPageState
    extends State<AlamatPage> {

  final alamatController =
      TextEditingController();

  final hpController =
      TextEditingController();

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(

        title: const Text(
          "Alamat Saya",
        ),

        backgroundColor:
            Colors.green,
      ),

      body: Padding(

        padding:
            const EdgeInsets.all(20),

        child: Column(

          children: [

            TextField(

              controller:
                  alamatController,

              maxLines: 3,

              decoration:
                  const InputDecoration(

                labelText:
                    "Alamat Rumah",

                border:
                    OutlineInputBorder(),
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            TextField(

              controller:
                  hpController,

              keyboardType:
                  TextInputType.phone,

              decoration:
                  const InputDecoration(

                labelText:
                    "Nomor HP",

                border:
                    OutlineInputBorder(),
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            ElevatedButton(

              onPressed: () {

                ScaffoldMessenger.of(
                        context)
                    .showSnackBar(

                  const SnackBar(
                    content: Text(
                      "Data berhasil disimpan",
                    ),
                  ),
                );
              },

              child: const Text(
                "SIMPAN",
              ),
            ),
          ],
        ),
      ),
    );
  }
}
/* ================= AdminTransaksipage ================= */

class AdminTransaksiPage extends StatefulWidget {
  const AdminTransaksiPage({super.key});

  @override
  State<AdminTransaksiPage> createState() =>
      _AdminTransaksiPageState();
}

class _AdminTransaksiPageState
    extends State<AdminTransaksiPage> {

  List<Map<String, dynamic>> riwayat = [];

  @override
  void initState() {
    super.initState();
    loadTransaksi();
  }

  Future<void> loadTransaksi() async {

    riwayat.clear();

    final snapshot = await FirebaseFirestore.instance
        .collection("transaksi")
        .orderBy("tanggal", descending: true)
        .get();

    for (var doc in snapshot.docs) {

      riwayat.add({

        "id": doc.id,

        "nama": doc["nama"],

        "jumlah": doc["jumlah"],

        "metode": doc["metode"],

        "total": doc["total"],

        "status": doc["status"],

      });

    }

    setState(() {});

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Data Transaksi"),
        backgroundColor: Colors.green,
      ),

      body: riwayat.isEmpty

          ? const Center(
              child: Text("Belum Ada Transaksi"),
            )

          : ListView.builder(

              itemCount: riwayat.length,

              itemBuilder: (_, index) {

                return Card(

                  margin: const EdgeInsets.all(10),

                  child: ListTile(

                    leading: const Icon(
                      Icons.shopping_bag,
                      color: Colors.green,
                    ),

                    title: Text(
                      riwayat[index]["nama"],
                    ),

                    subtitle: Text(

                      "Jumlah : ${riwayat[index]["jumlah"]}\n"
                      "Metode : ${riwayat[index]["metode"]}\n"
                      "Total : Rp ${riwayat[index]["total"]}\n"
                      "Status : ${riwayat[index]["status"]}",

                    ),

                    trailing: riwayat[index]["status"] == "Lunas"

                        ? const Icon(
                            Icons.check_circle,
                            color: Colors.green,
                          )

                        : ElevatedButton(

                            onPressed: () async {

                              await FirebaseFirestore.instance
                                  .collection("transaksi")
                                  .doc(riwayat[index]["id"])
                                  .update({

                                "status": "Lunas",

                              });

                              await loadTransaksi();

                              ScaffoldMessenger.of(context)
                                  .showSnackBar(

                                const SnackBar(

                                  content: Text(
                                    "Pembayaran berhasil diverifikasi",
                                  ),

                                ),

                              );

                            },

                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                            ),

                            child: const Text(

                              "Verifikasi",

                              style: TextStyle(
                                color: Colors.white,
                              ),

                            ),

                          ),

                  ),

                );

              },

            ),

    );

  }

}
              

/* ================= HalamanStatistikPage ================= */

class StatistikPage extends StatefulWidget {
  const StatistikPage({super.key});

  @override
  State<StatistikPage> createState() =>
      _StatistikPageState();
}

class _StatistikPageState
    extends State<StatistikPage> {

  int touchedIndex = -1;

  @override
  Widget build(BuildContext context) {

    int urea = 0;
    int npk = 0;
    int za = 0;

    for (var item in riwayat) {

      if (item["nama"] == "Pupuk Urea") {
        urea += item["jumlah"] as int;
      }

      if (item["nama"] == "Pupuk NPK") {
        npk += item["jumlah"] as int;
      }

      if (item["nama"] == "Pupuk ZA") {
        za += item["jumlah"] as int;
      }
    }

    return Scaffold(

      appBar: AppBar(
        title: const Text("Statistik"),
        backgroundColor: Colors.green,
      ),

      body: SingleChildScrollView(

        child: Padding(
          padding: const EdgeInsets.all(20),

          child: Column(

            children: [

              const Text(
                "Grafik Penjualan",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              SizedBox(
                height: 300,

                child: PieChart(

                  PieChartData(

                    pieTouchData:

                        PieTouchData(

                      touchCallback:
                          (event, response) {

                        setState(() {

                          touchedIndex =
                              response
                                      ?.touchedSection
                                      ?.touchedSectionIndex ??
                                  -1;

                        });

                      },
                    ),

                    sections: [

                      PieChartSectionData(
                        value:
                            urea.toDouble(),
                        title:
                            "Urea\n$urea",
                        radius:
                            touchedIndex == 0
                                ? 120
                                : 100,
                      ),

                      PieChartSectionData(
                        value:
                            npk.toDouble(),
                        title:
                            "NPK\n$npk",
                        radius:
                            touchedIndex == 1
                                ? 120
                                : 100,
                      ),

                      PieChartSectionData(
                        value:
                            za.toDouble(),
                        title:
                            "ZA\n$za",
                        radius:
                            touchedIndex == 2
                                ? 120
                                : 100,
                      ),

                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),

              const Text(
                "Diagram Batang",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              SizedBox(

                height: 300,

                child: BarChart(

                  BarChartData(

                    barGroups: [

                      BarChartGroupData(
                        x: 0,
                        barRods: [
                          BarChartRodData(
                            toY:
                                urea.toDouble(),
                          )
                        ],
                      ),

                      BarChartGroupData(
                        x: 1,
                        barRods: [
                          BarChartRodData(
                            toY:
                                npk.toDouble(),
                          )
                        ],
                      ),

                      BarChartGroupData(
                        x: 2,
                        barRods: [
                          BarChartRodData(
                            toY:
                                za.toDouble(),
                          )
                        ],
                      ),

                    ],

                  ),
                ),
              ),

            ],
          ),
        ),
      ),
    );
  }
}

/* ================= CheckoutPage ================= */

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() =>
      _CheckoutPageState();
}

class _CheckoutPageState
    extends State<CheckoutPage> {

  String metode = "Dana";

  final alamatController =
      TextEditingController(
    text: "Jl. Sawah No.5, Palembang",
  );

  int get totalBelanja {

    int total = 0;

    for (var item in keranjang) {

      total +=
          (item["harga"] as int) *
          (item["jumlah"] as int);
    }

    return total;
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Checkout"),
        backgroundColor: Colors.green,
      ),

      body: SingleChildScrollView(

        padding: const EdgeInsets.all(15),

        child: Column(

          children: [

            Card(
              child: Padding(
                padding:
                    const EdgeInsets.all(15),

                child: Column(

                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [

                    const Text(
                      "Ringkasan Pesanan",
                      style: TextStyle(
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    ...keranjang.map(
                      (item) {

                        return Row(

                          mainAxisAlignment:
                              MainAxisAlignment
                                  .spaceBetween,

                          children: [

                            Text(
                              "${item["nama"]} x${item["jumlah"]}",
                            ),

                            Text(
                              "Rp ${(item["harga"] as int) * (item["jumlah"] as int)}",
                            ),

                          ],
                        );
                      },
                    ),

                    const Divider(),

                    Row(

                      mainAxisAlignment:
                          MainAxisAlignment
                              .spaceBetween,

                      children: [

                        const Text(
                          "Total",
                          style: TextStyle(
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),

                        Text(
                          "Rp $totalBelanja",
                          style:
                              const TextStyle(
                            color:
                                Colors.green,
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),

                      ],
                    ),

                  ],
                ),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller:
                  alamatController,
              maxLines: 3,
              decoration:
                  const InputDecoration(
                labelText:
                    "Alamat Pengiriman",
                border:
                    OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            DropdownButtonFormField(
              
              value: metode,

              items: const [

                DropdownMenuItem(
                  value: "Dana",
                  child: Text("Dana"),
                ),

        
                DropdownMenuItem( 
                  value: "QRIS",
                  child:
                      Text("QRIS"),
                ),
              ],

              onChanged: (value) {

                setState(() {

                  metode =
                      value.toString();

                });

              },

            ),
                if (metode == "QRIS")
                   Container(
                  margin: const EdgeInsets.only(
                   top: 20,
                   ),

                    padding: const EdgeInsets.all(
                      20,
                       ),

                        decoration: BoxDecoration(

                     border: Border.all(
                     color: Colors.green,
                     ),

                      borderRadius:
                    BorderRadius.circular(15),

                      ),

                    child: Column(

                      children: [

                        Image.asset(
                        "assets/images/qris.jpg",
                        height: 220,
                        fit: BoxFit.contain,
                        ),

                        const SizedBox(
                          height: 10,
                        ),

                          Text(

                            "Silakan scan QRIS untuk melakukan pembayaran\nRp $totalBelanja",

                            textAlign:
                                TextAlign.center,

                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight:
                                  FontWeight.bold,
                            ),

                          ),

                        ],

                      ),

                    ),

            const SizedBox(height: 20),

            SizedBox(

              width: double.infinity,

              child: ElevatedButton(

                style:
                    ElevatedButton.styleFrom(
                  backgroundColor:
                      Colors.green,
                ),

                onPressed: () {

                  for (var item
                      in keranjang) {

                    riwayat.add({

                      "id": "TRX${riwayat.length + 1}",

                      "nama":
                          item["nama"],

                      "jumlah":
                          item["jumlah"],

                      "total":
                          (item["harga"]
                                  as int) *
                              (item["jumlah"]
                                  as int),

                      "metode":
                          metode,

                      "tanggal": DateTime.now().toString(),

                      "status":
                          "Menunggu Verifikasi",

                      "bukti": "uploads transaksi.jpg",

                    });

                  }

                  keranjang.clear();

                  saveData();

                  Navigator.pop(
                      context);

                  ScaffoldMessenger.of(
                          context)
                      .showSnackBar(

                    const SnackBar(
                      content: Text(
                        "Pembayaran berhasil dikirim. Menunggu verifikasi admin",
                      ),
                    ),

                  );

                },

                child: Text(
                  "- Rp $totalBelanja",
                ),

              ),

            ),

          ],
        ),
      ),
    );
  }
}