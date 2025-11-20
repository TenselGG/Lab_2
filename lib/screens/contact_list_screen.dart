import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/contact.dart';
import '../widgets/contact_tile.dart';
import 'contact_form_screen.dart';

class ContactListScreen extends StatefulWidget {
  const ContactListScreen({super.key});

  @override
  State<ContactListScreen> createState() => _ContactListScreenState();
}

class _ContactListScreenState extends State<ContactListScreen> {
  final List<Contact> _contacts = [];

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  Future<void> _loadContacts() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? contactsJson = prefs.getStringList('contacts');

    if (contactsJson != null) {
      setState(() {
        _contacts.addAll(
          contactsJson.map(
            (jsonString) => Contact.fromJson(jsonDecode(jsonString)),
          ),
        );
        _sortContacts();
      });
    }
  }

  Future<void> _saveContacts() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> contactsJson = _contacts
        .map((contact) => jsonEncode(contact.toJson()))
        .toList();

    await prefs.setStringList('contacts', contactsJson);
  }

  void _sortContacts() {
    _contacts.sort((a, b) => a.name.compareTo(b.name));
    _saveContacts();
  }

  void _openAddContactScreen() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => const ContactFormScreen(),
    ).then((newContact) {
      if (newContact != null && newContact is Contact) {
        setState(() {
          _contacts.add(newContact);
        });
        _sortContacts();
      }
    });
  }

  void _openEditContactScreen(Contact contactToEdit, int index) {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (ctx) => ContactFormScreen(initialContact: contactToEdit),
          ),
        )
        .then((updatedContact) {
          if (updatedContact != null && updatedContact is Contact) {
            setState(() {
              _contacts[index].name = updatedContact.name;
              _contacts[index].phone = updatedContact.phone;
            });
            _sortContacts();
          }
        });
  }

  void _handleCall(Contact contact) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Виклик ${contact.name}: ${contact.phone}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Список Контактів'),
        backgroundColor: Colors.blueAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add),
            onPressed: _openAddContactScreen,
          ),
        ],
      ),
      body: _contacts.isEmpty
          ? const Center(
              child: Text('Список контактів порожній. Додайте перший контакт!'),
            )
          : ListView.builder(
              itemCount: _contacts.length,
              itemBuilder: (context, index) {
                final contact = _contacts[index];

                return Dismissible(
                  key: ValueKey(contact.phone),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(
                      Icons.delete,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),

                  onDismissed: (direction) {
                    final removedContact = contact;
                    final removedIndex = index;

                    setState(() {
                      _contacts.removeAt(index);
                    });
                    _saveContacts();

                    ScaffoldMessenger.of(context).clearSnackBars();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Контакт ${removedContact.name} видалено',
                        ),
                        action: SnackBarAction(
                          label: 'СКАСУВАТИ',
                          onPressed: () {
                            setState(() {
                              _contacts.insert(removedIndex, removedContact);
                            });
                            _sortContacts();
                          },
                        ),
                        duration: const Duration(seconds: 3),
                      ),
                    );
                  },

                  child: InkWell(
                    onTap: () => _openEditContactScreen(contact, index),
                    child: ContactTile(
                      contact: contact,
                      onCall: () => _handleCall(contact),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
