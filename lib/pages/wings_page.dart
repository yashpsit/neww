import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/custom_drawer.dart';

class WingsPage extends StatefulWidget {
  const WingsPage({super.key});

  @override
  State<WingsPage> createState() => _WingsPageState();
}

class _WingsPageState extends State<WingsPage> {
  List<Map<String, dynamic>> _wings = [];
  bool _isLoading = true;

  // Controllers for adding new wing
  final _wingNameController = TextEditingController();
  final _maintenanceController = TextEditingController();
  final _bhkController = TextEditingController();
  final _floorsController = TextEditingController();
  final _flatsPerFloorController = TextEditingController();

  // Add these controllers to your _WingsPageState class
  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();
  final _occupationController = TextEditingController();
  final _floorController = TextEditingController();
  final _flatNoController = TextEditingController();
  final _totalPersonsController = TextEditingController();
  final _childrensController = TextEditingController();
  final _seniorCitizensController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchWings();
  }

  @override
  void dispose() {
    _wingNameController.dispose();
    _maintenanceController.dispose();
    _bhkController.dispose();
    _floorsController.dispose();
    _flatsPerFloorController.dispose();
    _nameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _occupationController.dispose();
    _floorController.dispose();
    _flatNoController.dispose();
    _totalPersonsController.dispose();
    _childrensController.dispose();
    _seniorCitizensController.dispose();
    super.dispose();
  }

  Future<void> _fetchWings() async {
    try {
      final wings = await ApiService().getWings();
      setState(() {
        _wings = wings;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      }
    }
  }

  void _showAddWingDialog() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Add New Wing',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _wingNameController,
                decoration: _inputDecoration('Wing Name'),
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _maintenanceController,
                decoration: _inputDecoration('Maintenance Amount'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _bhkController,
                decoration: _inputDecoration('BHK'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _floorsController,
                decoration: _inputDecoration('Number of Floors'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _flatsPerFloorController,
                decoration: _inputDecoration('Flats per Floor'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: _addWing,
                    child: const Text('Add Wing'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _addWing() async {
    if (_wingNameController.text.isEmpty ||
        _maintenanceController.text.isEmpty ||
        _bhkController.text.isEmpty ||
        _floorsController.text.isEmpty ||
        _flatsPerFloorController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
      return;
    }

    try {
      // Parse string values to appropriate numeric types
      final maintenance = double.tryParse(_maintenanceController.text);
      final bhk = int.tryParse(_bhkController.text);
      final floors = int.tryParse(_floorsController.text);
      final flatsPerFloor = int.tryParse(_flatsPerFloorController.text);

      // Validate parsed values
      if (maintenance == null ||
          bhk == null ||
          floors == null ||
          flatsPerFloor == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter valid numbers')),
        );
        return;
      }

      final success = await ApiService().addWing(
        wingName: _wingNameController.text,
        maintenance: maintenance,
        bhk: bhk,
        floors: floors,
        flatsPerFloor: flatsPerFloor,
      );

      if (success) {
        Navigator.pop(context);
        _fetchWings();
        _clearControllers();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Wing added successfully')),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    }
  }

  void _clearControllers() {
    _wingNameController.clear();
    _maintenanceController.clear();
    _bhkController.clear();
    _floorsController.clear();
    _flatsPerFloorController.clear();
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      filled: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Society Wings',
        showBackButton: false,
      ),
      drawer: const CustomDrawer(),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                _buildHeaderSection(),
                _wings.isEmpty
                    ? SliverFillRemaining(child: _buildEmptyState())
                    : _buildWingsList(),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddWingDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add Wing'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildHeaderSection() {
    return SliverToBoxAdapter(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Theme.of(context).primaryColor,
              Theme.of(context).primaryColor.withOpacity(0.8),
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Wings Overview',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                _buildOverviewCard(
                  'Total Wings',
                  _wings.length.toString(),
                  Icons.apartment,
                ),
                const SizedBox(width: 16),
                _buildOverviewCard(
                  'Total Flats',
                  _calculateTotalFlats().toString(),
                  Icons.door_front_door,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewCard(String title, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Theme.of(context).primaryColor),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildWingsList() {
    // Group wings by BHK
    final Map<String, List<Map<String, dynamic>>> wingsByBHK = {};
    for (var wing in _wings) {
      final bhk = '${wing['bhk']} BHK';
      if (!wingsByBHK.containsKey(bhk)) {
        wingsByBHK[bhk] = [];
      }
      wingsByBHK[bhk]!.add(wing);
    }

    return SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final bhk = wingsByBHK.keys.elementAt(index);
            final wings = wingsByBHK[bhk]!;
            
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 16, 4, 12),
                  child: Row(
                    children: [
                      Text(
                        bhk,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${wings.length} ${wings.length == 1 ? 'Wing' : 'Wings'}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[700],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                ...wings.map((wing) => _buildWingCard(wing)),
                if (index < wingsByBHK.length - 1)
                  const Divider(height: 32),
              ],
            );
          },
          childCount: wingsByBHK.length,
        ),
      ),
    );
  }

  Widget _buildWingCard(Map<String, dynamic> wing) {
    final floors = int.parse(wing['floors'].toString());
    final flatsPerFloor = int.parse(wing['flats_per_floor'].toString());
    final totalFlats = floors * flatsPerFloor;
    final maintenance = double.parse(wing['maintenance'].toString());

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: () => _showWingDetails(wing),
        borderRadius: BorderRadius.circular(20),
        child: Column(
          children: [
            // Header Section
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.grey[300]!,
                        width: 2,
                      ),
                    ),
                    child: Text(
                      wing['wing_name'][0],
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          wing['wing_name'],
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${wing['bhk']} BHK',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '$totalFlats Units',
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Stats Section
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    children: [
                      _buildWingStatBox(
                        'Floors',
                        floors.toString(),
                        Icons.stairs_rounded,
                      ),
                      const SizedBox(width: 12),
                      _buildWingStatBox(
                        'Flats/Floor',
                        flatsPerFloor.toString(),
                        Icons.grid_view_rounded,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.account_balance_wallet_rounded,
                          color: Colors.green[700],
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Monthly Maintenance',
                              
                              style: TextStyle(
                                color: Colors.green[700],
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              '₹${maintenance.toStringAsFixed(0)}',
                              style: TextStyle(
                                color: Colors.green[900],
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWingStatBox(String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: Colors.grey[700],
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  int _calculateTotalFlats() {
    return _wings.fold(0, (total, wing) {
      final floors = int.parse(wing['floors'].toString());
      final flatsPerFloor = int.parse(wing['flats_per_floor'].toString());
      return total + (floors * flatsPerFloor);
    });
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.apartment, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No wings found',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add wings to your society',
            style: TextStyle(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  void _showWingDetails(Map<String, dynamic> wing) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.white,
                    radius: 24,
                    child: Text(
                      wing['wing_name'].toString()[0],
                      style: TextStyle(
                        color: Theme.of(context).primaryColor,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          wing['wing_name'].toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${wing['bhk']} BHK Wing',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  _buildDetailTile(
                    icon: Icons.currency_rupee,
                    label: 'Maintenance',
                    value:
                        '₹${double.parse(wing['maintenance'].toString()).toStringAsFixed(2)}',
                  ),
                  _buildDetailTile(
                    icon: Icons.stairs,
                    label: 'Number of Floors',
                    value: wing['floors'].toString(),
                  ),
                  _buildDetailTile(
                    icon: Icons.grid_view,
                    label: 'Flats per Floor',
                    value: wing['flats_per_floor'].toString(),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Close'),
                      ),
                     
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailTile({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Theme.of(context).primaryColor, size: 20),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
}
