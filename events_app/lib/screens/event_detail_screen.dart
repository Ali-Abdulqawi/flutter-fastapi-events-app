import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../models/event.dart';
import '../widgets/event_card.dart' show isArabic;

class EventDetailScreen extends StatelessWidget {
  final Event event;

  const EventDetailScreen({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final rtl = isArabic(event.title);

    return Scaffold(
      appBar: AppBar(title: const Text('Event details')),
      body: Directionality(
        textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(event.title, style: text.headlineSmall),
            const SizedBox(height: 16),
            _InfoRow(
              icon: Icons.calendar_today,
              text: DateFormat('EEEE, d MMMM yyyy').format(event.date),
            ),
            _InfoRow(
              icon: Icons.schedule,
              text: DateFormat('HH:mm').format(event.date),
            ),
            _InfoRow(icon: Icons.place_outlined, text: event.location),
            const Divider(height: 32),
            Text('About', style: text.titleMedium),
            const SizedBox(height: 8),
            Text(
              event.description.isEmpty
                  ? 'No description provided.'
                  : event.description,
              style: text.bodyLarge?.copyWith(height: 1.5),
            ),
            const SizedBox(height: 24),
            Text('Event #${event.id}',
                style: text.bodySmall?.copyWith(color: scheme.outline)),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
