import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/society_image.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/custom_drawer.dart';
import '../services/api_service.dart';
import '../user_credentials.dart';

class SocietyProfilePage extends StatefulWidget {
  const SocietyProfilePage({super.key});

  @override
  State<SocietyProfilePage> createState() => _SocietyProfilePageState();
}

class _SocietyProfilePageState extends State<SocietyProfilePage> {
  bool _isLoading = true;
  Map<String, dynamic> _societyProfile = {};
  List<SocietyImage> _societyImages = [];
  bool _isLoadingImages = true;
  String? _selectedCategory;

  bool get isAdmin => UserCredentials().role == '1';

  List<SocietyImage> get filteredImages => _selectedCategory == null
      ? _societyImages
      : _societyImages.where((image) => image.category == _selectedCategory).toList();

  @override
  void initState() {
    super.initState();
    _fetchSocietyProfile();
    _fetchSocietyImages();
  }

  Future<void> _fetchSocietyProfile() async {
    try {
      final infraCode = UserCredentials().infra_code;
      if (infraCode == null) {
        throw Exception('User credentials not found');
      }

      final profileData = await ApiService().getSocietyProfile(infraCode);
      setState(() {
        _societyProfile = profileData;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    }
  }

  Future<void> _fetchSocietyImages() async {
    try {
      final infraCode = UserCredentials().infra_code.toString();
      if (infraCode == '') {
        throw Exception('User credentials not found');
      }

      print('Fetching images for infra code: $infraCode');
      final images = await ApiService().getSocietyImages(infraCode);
      print('Fetched images: ${images.length}');
      for (var image in images) {
        print('Image URL: ${image.imageUrl}');
      }

      if (!mounted) return;
      
      setState(() {
        _societyImages = images;
        _isLoadingImages = false;
      });
    } catch (e) {
      print('Error in _fetchSocietyImages: $e');
      if (!mounted) return;
      
      setState(() {
        _isLoadingImages = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading images: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Society Profile'),
      drawer: const CustomDrawer(),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Theme.of(context).primaryColor.withOpacity(0.05),
                    Colors.white,
                    Theme.of(context).primaryColor.withOpacity(0.02),
                  ],
                ),
              ),
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Column(
                      children: [
                        _buildHeaderCard(),
                        _buildContent(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Theme.of(context).primaryColor,
            Theme.of(context).primaryColor.withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).primaryColor.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _societyProfile['infra_name'] ?? '',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _societyProfile['category'] ?? '',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          _buildModernSection(
            'Basic Information',
            Icons.info_outline,
            _buildBasicInfo(),
          ),
          _buildModernSection(
            'Contact Information',
            Icons.contact_phone_outlined,
            _buildContactInfo(),
          ),
          _buildModernSection(
            'Location',
            Icons.location_on_outlined,
            _buildAddress(),
          ),
          _buildModernSection(
            'Society Documents',
            Icons.folder_outlined,
            _buildDocuments(),
            action: isAdmin
                ? IconButton(
                    icon: const Icon(Icons.add_photo_alternate_outlined),
                    onPressed: _uploadNewImage,
                  )
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildModernSection(String title, IconData icon, Widget child, {Widget? action}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 0,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.05),
              ),
              child: Row(
                children: [
                  Icon(
                    icon,
                    size: 24,
                    color: Theme.of(context).primaryColor,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  const Spacer(),
                  if (action != null) action,
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: child,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBasicInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Basic Information',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 16),
        _buildInfoRow('Society Name', _societyProfile['infra_name'] ?? ''),
        _buildInfoRow('Category', _societyProfile['category'] ?? ''),
        _buildInfoRow('Infrastructure Code', _societyProfile['infra_code'] ?? ''),
        _buildInfoRow('Wings/Sectors', _societyProfile['wing_sector']?.toString() ?? ''),
        _buildInfoRow('Registration Date', _formatDate(_societyProfile['reg_date'])),
      ],
    );
  }

  Widget _buildContactInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Contact Information',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 16),
        _buildInfoRow('Contact Person', _societyProfile['contact_name'] ?? ''),
        _buildContactRow(
          'Phone',
          _societyProfile['contact_no']?.toString() ?? '',
        ),
        _buildContactRow(
          'Email',
          _societyProfile['email'] ?? '',
        ),
        _buildInfoRow('Builder', _societyProfile['builder_name'] ?? ''),
      ],
    );
  }

  Widget _buildAddress() {
    final fullAddress = [
      _societyProfile['address'],
      _societyProfile['address2'],
      _societyProfile['area'],
      _societyProfile['city'],
      _societyProfile['pincode'],
    ].where((e) => e != null && e.toString().isNotEmpty).join(', ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Location',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 16),
        Text(
          fullAddress,
          style: const TextStyle(fontSize: 16, height: 1.5),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildDocuments() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        
        const SizedBox(height: 16),
        if (_isLoadingImages)
          const Center(child: CircularProgressIndicator())
        else if (_societyImages.isEmpty)
          const Text('No documents available')
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _societyImages.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final image = _societyImages[index];
              return _buildDocumentItem(image);
            },
          ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              height: 1.3,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactRow(String label, String value, {VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 4),
          InkWell(
            onTap: onTap,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 16,
                color: onTap != null ? Theme.of(context).primaryColor : null,
                decoration: onTap != null ? TextDecoration.underline : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _uploadNewImage() async {
    final ImagePicker picker = ImagePicker();
  
    // Show dialog to select image category
    final String? category = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Select Image Category'),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, 'Rules'),
            child: const Text('Society Rules'),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, 'Plans'),
            child: const Text('Society Plans'),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, 'Events'),
            child: const Text('Society Events'),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, 'Other'),
            child: const Text('Other'),
          ),
        ],
      ),
    );

    if (category == null) return;

    try {
      // Pick image
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
      if (image == null) return;

      // Show title input dialog
      final controller = TextEditingController();
      final String? title = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Enter Image Title'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(hintText: 'Enter title'),
            onSubmitted: (value) => Navigator.pop(context, value),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, controller.text),
              child: const Text('Upload'),
            ),
          ],
        ),
      );

      if (title == null || title.isEmpty) return;

      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      // Upload image
      final imageBytes = await image.readAsBytes();
      await ApiService().uploadSocietyImage(
        infraCode: UserCredentials().infra_code.toString(),
        title: title,
        category: category,
        imageBytes: imageBytes,
        fileName: image.name,
      );

      // Hide loading indicator
      Navigator.pop(context);

      // Refresh images
      await _fetchSocietyImages();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Image uploaded successfully')),
      );
    } catch (e) {
      // Hide loading indicator if visible
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error uploading image: ${e.toString()}')),
      );
    }
  }

  void _viewImage(SocietyImage image) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(
              title: Text(image.title),
              leading: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            InteractiveViewer(
              child: Image.network(
                image.imageUrl,
                fit: BoxFit.contain,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Center(
                    child: CircularProgressIndicator(
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                              loadingProgress.expectedTotalBytes!
                          : null,
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  print('Error loading image: $error');
                  return Container(
                    color: Colors.grey[200],
                    child: const Center(
                      child: Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 48,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return '';
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateStr;
    }
  }

  Widget _buildDocumentItem(SocietyImage image) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.grey[50],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.insert_drive_file,
            color: Theme.of(context).primaryColor,
          ),
        ),
        title: Text(
          image.title,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 16,
          ),
        ),
        subtitle: Text(
          image.category,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 14,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(
                Icons.visibility_outlined,
                color: Theme.of(context).primaryColor,
              ),
              onPressed: () => _viewImage(image),
            ),
            if (isAdmin)
              IconButton(
                icon: const Icon(
                  Icons.delete_outline,
                  color: Colors.red,
                ),
                onPressed: () => _confirmDelete(image),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(SocietyImage image) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Document'),
        content: Text('Are you sure you want to delete "${image.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        // Show loading indicator
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const Center(child: CircularProgressIndicator()),
        );

        await ApiService().deleteSocietyDocument(image.id);

        // Hide loading indicator
        Navigator.pop(context);

        // Refresh images
        await _fetchSocietyImages();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Document deleted successfully')),
          );
        }
      } catch (e) {
        // Hide loading indicator if visible
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error deleting document: ${e.toString()}')),
          );
        }
      }
    }
  }
}
