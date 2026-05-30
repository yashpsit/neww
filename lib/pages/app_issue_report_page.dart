import 'package:flutter/material.dart';
import '../widgets/custom_app_bar.dart';
import '../services/api_service.dart';
import '../user_credentials.dart';
import '../widgets/custom_drawer.dart';


class AppIssueReportPage extends StatefulWidget {
  const AppIssueReportPage({super.key});

  @override
  State<AppIssueReportPage> createState() => _AppIssueReportPageState();
}

class _AppIssueReportPageState extends State<AppIssueReportPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _selectedCategory = 'Login Issues';
  // ignore: unused_field
  bool _isLoading = false;
  int _currentStep = 0;
  bool _canSubmit = false;
  String _selectedPlatform = 'Android';

  final List<String> _platforms = ['Android', 'iOS'];

  final List<String> _categories = [
    'Login Issues',
    'Performance Problems',
    'Feature Request',
    'UI/Design Issues',
    'Data Loading Issues',
    'Notification Problems',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
  }

  
  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submitIssue() async {
    setState(() => _isLoading = true);

    try {
      final userId = UserCredentials().user_id;
      if (userId == null) {
        throw Exception('User ID not found');
      }

      final result = await ApiService().submitAppIssue(
        title: _titleController.text,
        description: _descriptionController.text,
        category: _selectedCategory,
        platform: _selectedPlatform, // Update this line
        userId: userId,
      );

      if (!mounted) return;

      if (result['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Issue reported successfully'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context); // Close the report issue page
      } else {
        throw Exception(result['message'] ?? 'Failed to submit issue');
      }
    } catch (e) {
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      appBar: const CustomAppBar(title: 'Report Issue'),
      drawer: const CustomDrawer(),
      body: Form(  // Add this Form widget
        key: _formKey,
        child: Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Theme.of(context).primaryColor,
            ),
          ),
          child: Stepper(
            currentStep: _currentStep,
            type: StepperType.horizontal,
            controlsBuilder: (context, controls) => Padding(
              padding: const EdgeInsets.only(top: 20),
              child: Row(
                children: [
                  if (_currentStep > 0)
                    OutlinedButton(
                      onPressed: controls.onStepCancel,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                      child: const Text('Previous'),
                    ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _currentStep == 2 && _canSubmit
                        ? _submitIssue
                        : controls.onStepContinue,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                    child: Text(_currentStep == 2 ? 'Submit' : 'Next'),
                  ),
                ],
              ),
            ),
            onStepContinue: () {
              if (_currentStep < 2) {
                setState(() => _currentStep++);
              }
            },
            onStepCancel: () {
              if (_currentStep > 0) {
                setState(() => _currentStep--);
              }
            },
            steps: [
              Step(
                title: const Text('Category'),
                content: _buildCategoryStep(isSmallScreen),
                isActive: _currentStep >= 0,
                state: _currentStep > 0 ? StepState.complete : StepState.indexed,
              ),
              Step(
                title: const Text('Details'),
                content: _buildDetailsStep(isSmallScreen),
                isActive: _currentStep >= 1,
                state: _currentStep > 1 ? StepState.complete : StepState.indexed,
              ),
              Step(
                title: const Text('Review'),
                content: _buildReviewStep(isSmallScreen),
                isActive: _currentStep >= 2,
                state: _currentStep == 2 ? StepState.indexed : StepState.indexed,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryStep(bool isSmallScreen) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepHeader(
          'Select Issue Category',
          'Choose the category that best describes your issue',
        ),
        const SizedBox(height: 24),
        ...List.generate(
          _categories.length,
          (index) => _buildCategoryTile(_categories[index]),
        ),
      ],
    );
  }

  Widget _buildCategoryTile(String category) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: RadioListTile<String>(
        value: category,
        groupValue: _selectedCategory,
        title: Text(category),
        subtitle: Text(_getCategoryDescription(category)),
        onChanged: (value) {
          setState(() => _selectedCategory = value!);
        },
      ),
    );
  }

  Widget _buildDetailsStep(bool isSmallScreen) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepHeader(
          'Provide Details',
          'Tell us more about the issue you\'re experiencing',
        ),
        const SizedBox(height: 24),
        // Add Platform Selector
        Container(
          margin: const EdgeInsets.only(bottom: 20),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            title: const Text('Platform'),
            trailing: DropdownButton<String>(
              value: _selectedPlatform,
              items: _platforms.map((String platform) {
                return DropdownMenuItem<String>(
                  value: platform,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        platform == 'Android' 
                            ? Icons.android 
                            : Icons.phone_iphone,
                        size: 20,
                        color: Theme.of(context).primaryColor,
                      ),
                      const SizedBox(width: 8),
                      Text(platform),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (String? newValue) {
                if (newValue != null) {
                  setState(() => _selectedPlatform = newValue);
                }
              },
              underline: Container(),
            ),
          ),
        ),
        // Existing form fields
        TextFormField(
          controller: _titleController,
          decoration: InputDecoration(
            labelText: 'Issue Title',
            hintText: 'Brief title of the issue',
            prefixIcon: const Icon(Icons.title),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          validator: (value) {  // Add validator
            if (value == null || value.isEmpty) {
              return 'Please enter an issue title';
            }
            return null;
          },
          onChanged: (_) => _validateForm(),
        ),
        const SizedBox(height: 20),
        TextFormField(
          controller: _descriptionController,
          maxLines: 5,
          decoration: InputDecoration(
            labelText: 'Description',
            hintText: 'Please describe the issue in detail...',
            alignLabelWithHint: true,
            prefixIcon: const Padding(
              padding: EdgeInsets.only(bottom: 80),
              child: Icon(Icons.description),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          validator: (value) {  // Add validator
            if (value == null || value.isEmpty) {
              return 'Please describe the issue';
            }
            if (value.length < 10) {
              return 'Description should be at least 10 characters';
            }
            return null;
          },
          onChanged: (_) => _validateForm(),
        ),
      ],
    );
  }

  Widget _buildReviewStep(bool isSmallScreen) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepHeader(
          'Review Information',
          'Please review your report before submitting',
        ),
        const SizedBox(height: 24),
        _buildReviewCard(
          'Platform',
          _selectedPlatform,
          _selectedPlatform == 'Android' ? Icons.android : Icons.phone_iphone,
        ),
        _buildReviewCard(
          'Category',
          _selectedCategory,
          Icons.category_outlined,
        ),
        _buildReviewCard(
          'Title',
          _titleController.text,
          Icons.title_outlined,
        ),
        _buildReviewCard(
          'Description',
          _descriptionController.text,
          Icons.description_outlined,
        ),
      ],
    );
  }

  Widget _buildStepHeader(String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).primaryColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard(String label, String value, IconData icon) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).primaryColor),
        title: Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
    );
  }

  String _getCategoryDescription(String category) {
    switch (category) {
      case 'Login Issues':
        return 'Problems with signing in or account access';
      case 'Performance Problems':
        return 'App running slowly or crashing';
      case 'Feature Request':
        return 'Suggest new features or improvements';
      case 'UI/Design Issues':
        return 'Problems with app appearance or layout';
      case 'Data Loading Issues':
        return 'Problems with loading or displaying data';
      case 'Notification Problems':
        return 'Issues with app notifications';
      default:
        return 'Other types of issues not listed above';
    }
  }

  void _validateForm() {
    setState(() {
      _canSubmit = _titleController.text.isNotEmpty &&
          _descriptionController.text.isNotEmpty;
    });
  }
}