// lib/screens/contacts_screen.dart
import 'package:flutter/material.dart';
import '../core/scroll_registrar.dart';
import '../core/utils.dart';

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({Key? key}) : super(key: key);
  @override
  _ContactsScreenState createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  final List<Map<String, String>> contacts = [
    {'title': 'Центральный офис', 'phone': '+373 22835454', 'email': 'reception@orhei-vit.com'},
    {'title': 'Директор по продажам', 'phone': '+373 22 835-420', 'email': 'dmitrii.cetvericov@orhei-vit.com'},
    {'title': 'Экспорт готовой продукции', 'phone': '+373 22 835-420', 'email': 'dmitrii.cetvericov@orhei-vit.com'},
    {'title': 'Экспорт / Импорт', 'phone': '+373 22835433 / +373 22835411', 'email': 'sfp@orhei-vit.com'},
    {'title': 'Заказы private label', 'phone': '+373 22 835-420', 'email': 'dmitrii.cetvericov@orhei-vit.com'},
    {'title': 'Закупка комплектующих', 'phone': '+373 69578571', 'email': 'veaceslav.brenici@orhei-vit.com'},
    {'title': 'Закупка сырья', 'phone': '+373 69115986', 'email': 'achizitii@orhei-vit.com'},
    {'title': 'HR', 'phone': '+373 79441151', 'email': 'hr@orhei-vit.com'},
  ];

  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    ScrollRegistrar.register(_scroll_controller_safe());
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _messageCtrl.dispose();
    ScrollRegistrar.unregister(_scroll_controller_safe());
    try { _scrollController.dispose(); } catch (_) {}
    super.dispose();
  }

  ScrollController _scroll_controller_safe() => _scrollController;

  Future<void> _makePhoneCall(String phone) async => await launchPhone(context, phone);
  Future<void> _launchEmail(String toEmail, {String? subject, String? body}) async => await launchEmail(context, toEmail, subject: subject, body: body);

  Future<void> _openMaps(String address) async => await openMaps(context, address);

  void _sendContactForm() {
    if (!_formKey.currentState!.validate()) return;
    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();
    final message = _messageCtrl.text.trim();

    final subject = 'Сообщение с приложения Orhei-Vit';
    final body = 'Имя: $name\nE-mail: $email\nТелефон: $phone\n\nСообщение:\n$message';

    _launchEmail('reception@orhei-vit.com', subject: subject, body: body);
  }

  @override
  Widget build(BuildContext context) {
    final officeAddress = 'Str. Industrială 40, Chișinău, Moldova';
    return Scaffold(
      appBar: AppBar(title: const Text('Контакты')),
      body: SingleChildScrollView(
        controller: _scroll_controller_safe(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(child: Text('КОНТАКТЫ', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold))),
            const SizedBox(height: 18),
            LayoutBuilder(builder: (context, constraints) {
              final width = constraints.maxWidth;
              final crossAxisCount = width > 900 ? 4 : (width > 600 ? 2 : 1);
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: contacts.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 2.0,
                ),
                itemBuilder: (context, index) {
                  final c = contacts[index];
                  return Card(
                    elevation: 1,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 8),
                          Divider(height: 8, thickness: 1, color: Colors.grey[300]),
                          const SizedBox(height: 8),
                          GestureDetector(onTap: () => _makePhoneCall(c['phone'] ?? ''), child: Text(c['phone'] ?? '', style: const TextStyle(color: Colors.blueAccent))),
                          const SizedBox(height: 6),
                          GestureDetector(onTap: () => _launchEmail(c['email'] ?? ''), child: Text(c['email'] ?? '', style: const TextStyle(color: Colors.blueAccent))),
                        ],
                      ),
                    ),
                  );
                },
              );
            }),
            const SizedBox(height: 22),
            const Text('Отправить сообщение', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Имя', border: OutlineInputBorder()), validator: (v) => (v == null || v.trim().isEmpty) ? 'Введите имя' : null),
                  const SizedBox(height: 10),
                  TextFormField(controller: _emailCtrl, decoration: const InputDecoration(labelText: 'E-mail', border: OutlineInputBorder()), keyboardType: TextInputType.emailAddress,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Введите e-mail';
                      final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
                      if (!emailRegex.hasMatch(v.trim())) return 'Неверный e-mail';
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  TextFormField(controller: _phoneCtrl, decoration: const InputDecoration(labelText: 'Телефон', border: OutlineInputBorder()), keyboardType: TextInputType.phone, validator: (v) => (v == null || v.trim().isEmpty) ? 'Введите телефон' : null),
                  const SizedBox(height: 10),
                  TextFormField(controller: _messageCtrl, decoration: const InputDecoration(labelText: 'Сообщение', border: OutlineInputBorder()), minLines: 3, maxLines: 6, validator: (v) => (v == null || v.trim().isEmpty) ? 'Введите сообщение' : null),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: ElevatedButton.icon(icon: const Icon(Icons.send), label: const Text('Отправить'), onPressed: _sendContactForm)),
                      const SizedBox(width: 12),
                      OutlinedButton.icon(icon: const Icon(Icons.map), label: const Text('Посмотреть на карте'), onPressed: () => _openMaps(officeAddress)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            const Text('Адрес офиса', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text(officeAddress),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
