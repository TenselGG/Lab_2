import 'package:flutter/material.dart';
import '../models/contact.dart';

class ContactFormScreen extends StatefulWidget {
  final Contact? initialContact;

  const ContactFormScreen({super.key, this.initialContact});

  @override
  State<ContactFormScreen> createState() => _ContactFormScreenState();
}

class _ContactFormScreenState extends State<ContactFormScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.initialContact != null) {
      _nameController.text = widget.initialContact!.name;
      _phoneController.text = widget.initialContact!.phone;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _submitData() {
    final enteredName = _nameController.text.trim();
    final enteredPhone = _phoneController.text.trim();

    if (enteredName.isEmpty || enteredPhone.isEmpty) {
      return;
    }

    final resultContact = Contact(name: enteredName, phone: enteredPhone);

    Navigator.of(context).pop(resultContact);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialContact != null;
    final titleText = isEditing ? 'Редагувати контакт' : 'Додати новий контакт';

    return Scaffold(
      appBar: AppBar(
        title: Text(titleText),
        backgroundColor: Colors.blueAccent,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(
            top: 16,
            left: 16,
            right: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Ім\'я',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),

              TextField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Телефон',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
              ),

              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _submitData,
                child: Text(isEditing ? 'Зберегти зміни' : 'Додати контакт'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
