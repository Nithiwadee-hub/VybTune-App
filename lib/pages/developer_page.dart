import 'package:flutter/material.dart';

class DeveloperPage extends StatelessWidget {
  const DeveloperPage({super.key});

  @override
  Widget build(BuildContext context) {
    final devs = [
      ("น.ส.นิธิวดี โพธิ์พันเหมือน", "6626101000", "เลขที่ 23"),
      ("นาย ภูริพัฒน์ จันทร์อักษร", "6626101166", "เลขที่ 38"),
      ("น.ส.ธันยพร แก้วโสภา", "6626104823", "เลขที่ 54"),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text("DEVELOPER")),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: devs.length,
        itemBuilder: (_, i) {
          final d = devs[i];
          return ListTile(
            leading: const CircleAvatar(radius: 30, child: Icon(Icons.person)),
            title: Text(d.$1, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text("รหัสนิสิต ${d.$2}\n${d.$3}"),
          );
        },
      ),
    );
  }
}
