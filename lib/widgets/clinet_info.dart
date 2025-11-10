import 'package:flutter/material.dart';
import '../models/client_model.dart';
import 'custome_text_field.dart';

class ClientInfoForm extends StatelessWidget {
  final Client client;
  final ValueChanged<Client> onChanged;

  const ClientInfoForm({super.key, required this.client, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final name = TextEditingController(text: client.name);
    final address = TextEditingController(text: client.address);
    final reference = TextEditingController(text: client.reference);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Client Information', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        CustomTextField(
          controller: name,
          label: 'Client Name',
          onChanged: (v) => onChanged(Client(name: v, address: client.address, reference: client.reference)),
        ),
        CustomTextField(
          controller: address,
          label: 'Address',
          onChanged: (v) => onChanged(Client(name: client.name, address: v, reference: client.reference)),
        ),
        CustomTextField(
          controller: reference,
          label: 'Reference',
          onChanged: (v) => onChanged(Client(name: client.name, address: client.address, reference: v)),
        ),
      ],
    );
  }
}
