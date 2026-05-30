// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../services/api_service.dart';
import '../user_credentials.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/custom_drawer.dart';
import '../widgets/property_listing_guard.dart';
// import 'package:path_provider/path_provider.dart';
import 'dart:convert';

import 'property_listing_page.dart';

class AddPropertyPage extends StatefulWidget {
  const AddPropertyPage({super.key});

  @override
  State<AddPropertyPage> createState() => _AddPropertyPageState();
}
class PropertyListingPage extends StatelessWidget {
  const PropertyListingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PropertyListingGuard(
      onViewExisting: () {
        Navigator.pushReplacementNamed(context, '/my-listings');
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('List Your Property'),
        ),
        body: AddPropertyPage(), // Your existing form widget
      ),
    );
  }
}
class _AddPropertyPageState extends State<AddPropertyPage> {
  final _formKey = GlobalKey<FormState>();
  final _propertyService = ApiService();
  bool _isLoading = false;
  final List<File> _selectedImages = [];
  final _picker = ImagePicker();

  final Map<String, dynamic> _propertyData = {
    'user_id': UserCredentials().user_id.toString(),
    'name': UserCredentials().name,
    'phone': UserCredentials().mobileNo,
    'flat_no': UserCredentials().flatNo,
    'property_type': 'Rent',
    'price': '',
    'description': '',
    'bedrooms': 1,
    'bathrooms': 1,
    'furnishing_status': 'Furnished',
    'available_from': null,
    'images': [],
  };

  Future<void> _pickImages() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage(
        imageQuality: 70, // Compress images to reduce size
        maxWidth: 1024, // Limit max width
        maxHeight: 1024, // Limit max height
      );

      if (images.isNotEmpty && mounted) {
        setState(() {
          _selectedImages.addAll(images.map((image) => File(image.path)));
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking images: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Add this method to handle single image picking as fallback
  Future<void> _pickSingleImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
        maxWidth: 1024,
        maxHeight: 1024,
      );

      if (image != null && mounted) {
        setState(() {
          _selectedImages.add(File(image.path));
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking image: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one image')),
      );
      return;
    }

    _formKey.currentState!.save();
    setState(() => _isLoading = true);

    try {
      // Convert images to base64 strings
      List<String> base64Images = [];
      for (File imageFile in _selectedImages) {
        List<int> imageBytes = await imageFile.readAsBytes();
        String base64Image = base64Encode(imageBytes);
        base64Images.add(base64Image);
      }

      // Update the property data with base64 encoded images
      final Map<String, dynamic> submitData = {
        ..._propertyData,
        'images': base64Images,
        'user_id': UserCredentials().user_id,
        'infra_code': UserCredentials().infra_code,
      };

      final result = await _propertyService.addPropertyListing(submitData);

      if (!mounted) return;

      if (result['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Property listed successfully')),
        );
       Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AdminPropertyListingsPage(),
            ),
          );
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(result['message'])));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error submitting form: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: 'List Property'),
      drawer: const CustomDrawer(),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).primaryColor.withOpacity(0.05),
              Colors.white,
            ],
          ),
        ),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                _buildHeader(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 800),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildPropertyTypeCards(),
                        _buildDetailsCard(),
                        _buildImagesCard(),
                        const SizedBox(height: 24),
                        _buildSubmitButton(),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey[200]!,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'List Your Property',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).primaryColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Share your property details to find the perfect match',
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildPropertyTypeCards() {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Row(
        children: [
          Expanded(
            child: _buildTypeCard(
              'Rent',
              Icons.home_outlined,
              _propertyData['property_type'] == 'Rent',
              () => setState(() => _propertyData['property_type'] = 'Rent'),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _buildTypeCard(
              'Sale',
              Icons.sell_outlined,
              _propertyData['property_type'] == 'Sale',
              () => setState(() => _propertyData['property_type'] = 'Sale'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsCard() {
    return Container(
      margin: const EdgeInsets.only(top: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey[200]!,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Basic Information', Icons.info_outline),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextFormField(
                  decoration: _inputDecoration('Price').copyWith(
                  prefixIcon: Icon(
                    Icons.currency_rupee,
                    color: Colors.grey[600],
                  ),
                  ),
                  validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter price';
                  }
                  return null;
                  },
                  onSaved: (value) => _propertyData['price'] = value,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  decoration: _inputDecoration('Description').copyWith(
                    prefixIcon: Icon(
                      Icons.description_outlined,
                      color: Colors.grey[600],
                    ),
                  ),
                  maxLines: 3,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter description';
                    }
                    return null;
                  },
                  onSaved: (value) => _propertyData['description'] = value,
                ),
              ],
            ),
          ),
          _buildSectionHeader('Features', Icons.room_preferences_outlined),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildAmenityRow(),
                const SizedBox(height: 16),
                _buildFurnishingStatus(),
                const SizedBox(height: 16),
                _buildAvailabilityDate(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).primaryColor),
          const SizedBox(width: 12),
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildImagesCard() {
    return Container(
      margin: const EdgeInsets.only(top: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey[200]!,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Property Images', Icons.image_outlined),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_selectedImages.isEmpty)
                  _buildImageUploadButton()
                else
                  _buildImageGrid(),
                if (_selectedImages.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      '${_selectedImages.length}/15 images selected',
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageUploadButton() {
    return InkWell(
      onTap:
          _selectedImages.length >= 15 ? null : () => _showImagePickerDialog(),
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(
              Icons.cloud_upload_outlined,
              size: 48,
              color: Theme.of(context).primaryColor,
            ),
            const SizedBox(height: 16),
            Text(
              'Upload Property Images',
              style: TextStyle(
                color: Theme.of(context).primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Upload up to 15 images',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: _selectedImages.length,
      itemBuilder: (context, index) {
        return Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                _selectedImages[index],
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
              ),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: IconButton(
                icon: const Icon(Icons.remove_circle),
                color: Colors.red,
                onPressed: () {
                  setState(() {
                    _selectedImages.removeAt(index);
                  });
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSubmitButton() {
    return ElevatedButton(
      onPressed: _isLoading ? null : _submitForm,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 0,
        backgroundColor: Theme.of(context).primaryColor,
      ),
      child:
          _isLoading
              ? const SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
              : const Text(
                'List Property',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
    );
  }

  void _showImagePickerDialog() {
    showDialog(
      context: context,
      builder:
          (context) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: const Icon(Icons.photo_library),
                    title: const Text('Pick Multiple Images'),
                    onTap: () {
                      Navigator.pop(context);
                      _pickImages();
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.photo_camera),
                    title: const Text('Take a Photo'),
                    onTap: () {
                      Navigator.pop(context);
                      _pickSingleImage();
                    },
                  ),
                ],
              ),
            ),
          ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      filled: true,
      fillColor: Colors.grey[50],
    );
  }

  Widget _buildTypeCard(
    String type,
    IconData icon,
    bool isSelected,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color:
                isSelected ? Theme.of(context).primaryColor : Colors.grey[300]!,
            width: 2,
          ),
          color:
              isSelected
                  ? Theme.of(context).primaryColor.withOpacity(0.1)
                  : Colors.white,
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 32,
              color:
                  isSelected
                      ? Theme.of(context).primaryColor
                      : Colors.grey[600],
            ),
            const SizedBox(height: 8),
            Text(
              type,
              style: TextStyle(
                fontSize: 16,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color:
                    isSelected
                        ? Theme.of(context).primaryColor
                        : Colors.grey[800],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAmenityRow() {
    return Row(
      children: [
        Expanded(
          child: _buildAmenityCounter(
            'Bedrooms',
            Icons.bed_outlined,
            _propertyData['bedrooms'],
            (value) => setState(() => _propertyData['bedrooms'] = value),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildAmenityCounter(
            'Bathrooms',
            Icons.bathroom_outlined,
            _propertyData['bathrooms'],
            (value) => setState(() => _propertyData['bathrooms'] = value),
          ),
        ),
      ],
    );
  }

  Widget _buildAmenityCounter(
    String label,
    IconData icon,
    int value,
    Function(int) onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: Theme.of(context).primaryColor, size: 20),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: value > 1 ? () => onChanged(value - 1) : null,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        Icons.remove,
                        size: 18,
                        color:
                            value > 1
                                ? Theme.of(context).primaryColor
                                : Colors.grey[400],
                      ),
                    ),
                  ),
                  Container(
                    width: 32,
                    alignment: Alignment.center,
                    child: Text(
                      value.toString(),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: value < 5 ? () => onChanged(value + 1) : null,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        Icons.add,
                        size: 18,
                        color:
                            value < 5
                                ? Theme.of(context).primaryColor
                                : Colors.grey[400],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFurnishingStatus() {
    return DropdownButtonFormField<String>(
      decoration: _inputDecoration('Furnishing Status'),
      value: _propertyData['furnishing_status'],
      items:
          ['Furnished', 'Semi-Furnished', 'Unfurnished'].map((status) {
            return DropdownMenuItem(value: status, child: Text(status));
          }).toList(),
      onChanged: (value) {
        setState(() => _propertyData['furnishing_status'] = value);
      },
    );
  }

  Widget _buildAvailabilityDate() {
    return TextFormField(
      decoration: _inputDecoration('Available From'),
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime.now(),
          lastDate: DateTime.now().add(const Duration(days: 365)),
        );
        if (date != null) {
          setState(() {
            _propertyData['available_from'] =
                date.toIso8601String().split('T')[0];
          });
        }
      },
      readOnly: true,
      controller: TextEditingController(
        text: _propertyData['available_from'] ?? '',
      ),
      validator: (value) {
        if (_propertyData['available_from'] == null) {
          return 'Please select date';
        }
        return null;
      },
    );
  }
}
