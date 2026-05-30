import 'package:flutter/material.dart';
import '../services/api_service.dart';

class PropertyListingGuard extends StatelessWidget {
  final Widget child;
  final VoidCallback onViewExisting;

  const PropertyListingGuard({
    super.key,
    required this.child,
    required this.onViewExisting,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: ApiService().checkExistingListing(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text('Error: ${snapshot.error}'),
          );
        }

        final hasListing = snapshot.data?['has_listing'] ?? false;
        // ignore: unused_local_variable
        final listingDetails = snapshot.data?['listing_details'];

        if (hasListing) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    size: 64,
                    color: Colors.orange,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'You already have an active property listing',
                    style: Theme.of(context).textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'You can only have one active listing at a time. Please delete your existing listing to create a new one.',
                    style: Theme.of(context).textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: onViewExisting,
                    icon: const Icon(Icons.visibility),
                    label: const Text('View Existing Listing'),
                  ),
                ],
              ),
            ),
          );
        }

        return child;
      },
    );
  }
} 