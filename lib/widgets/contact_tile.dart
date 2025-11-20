import 'package:flutter/material.dart';
import '../models/contact.dart';

class ContactTile extends StatelessWidget {
  final Contact contact;
  final VoidCallback? onDelete;
  final VoidCallback? onCall;

  const ContactTile({
    super.key,
    required this.contact,
    this.onDelete,
    this.onCall,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.phone, color: Colors.blueAccent),

      title: Text(
        contact.name,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),

      subtitle: Text(contact.phone),

      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.call, color: Colors.green),
            onPressed: onCall,
            tooltip: 'Зателефонувати',
          ),

          if (onDelete != null)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.redAccent),
              onPressed: onDelete,
              tooltip: 'Видалити контакт',
            ),
        ],
      ),
    );
  }
}
