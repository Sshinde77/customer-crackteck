import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants/api_constants.dart';
import '../constants/app_colors.dart';
import '../constants/core/secure_storage_service.dart';
import '../models/address_model.dart';
import '../models/quick_service_model.dart';
import '../services/api_service.dart';
import '../services/image_capture_service.dart';
import '../widgets/app_loading_screen.dart';
import 'address_screen.dart';
import 'payment_screen.dart';
import 'service_detail_screen.dart';

class ProductFormModel {
  int? selectedDeviceTypeId;
  final TextEditingController typeController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController modelNoController = TextEditingController();
  final TextEditingController macAddressController = TextEditingController();
  final TextEditingController purchaseDateController = TextEditingController();
  final TextEditingController brandController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final List<File> selectedImages = [];

  void dispose() {
    typeController.dispose();
    nameController.dispose();
    modelNoController.dispose();
    macAddressController.dispose();
    purchaseDateController.dispose();
    brandController.dispose();
    descriptionController.dispose();
  }

  bool get isValid {
    return selectedDeviceTypeId != null &&
        nameController.text.trim().isNotEmpty &&
        brandController.text.trim().isNotEmpty &&
        descriptionController.text.trim().isNotEmpty;
  }
}

class QuickServiceDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> serviceData;

  const QuickServiceDetailsScreen({super.key, required this.serviceData});

  @override
  State<QuickServiceDetailsScreen> createState() =>
      _QuickServiceDetailsScreenState();
}

class _QuickServiceDetailsScreenState extends State<QuickServiceDetailsScreen> {
  static const int _maxImagesPerProduct = 10;
  static const int _maxTotalImages = 20;
  static const int _maxImageBytesPerProduct = 20 * 1024 * 1024;
  static final Uri _macAddressPdfUri = Uri.parse(
    'https://crackteck.co.in/assets/files/MAC%20Address%20Instructions.pdf',
  );

  final _formKey = GlobalKey<FormState>();
  final List<ProductFormModel> _products = [ProductFormModel()];
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;
  bool _isPickingImage = false;
  bool _isDeviceTypeLoading = false;
  bool _preserveSelectedImagesOnDispose = false;
  List<DeviceTypeOption> _deviceTypes = [];

  static const int _addAddressDropdownValue = -1;
  bool _isAddressLoading = false;
  List<AddressModel> _addresses = [];
  int? _selectedAddressId;

  bool get _isFormValid {
    return _products.every((product) => product.isValid);
  }

  String? get _primaryMacAddress {
    for (final product in _products) {
      final macAddress = product.macAddressController.text.trim();
      if (macAddress.isNotEmpty) {
        return macAddress;
      }
    }
    return null;
  }

  void _logApiCall(String label, String method, String url, {Object? payload}) {
    debugPrint('[QuickServiceDetails] API Call: $label');
    debugPrint('[QuickServiceDetails] $method $url');
    if (payload != null) {
      debugPrint('[QuickServiceDetails] Payload: $payload');
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_recoverLostImage());
      _fetchAddresses();
      _fetchDeviceTypes();
    });
  }

  Future<void> _recoverLostImage() async {
    final result = await ImageCaptureService.retrieveLostImage(
      picker: _picker,
      maxBytes: 4 * 1024 * 1024,
    );
    if (!mounted || result == null || result.cancelled) return;

    if (result.file == null) {
      _showSnackBar(result.message ?? 'Unable to restore captured image.');
      return;
    }

    final targetProduct = _products.first;
    if (targetProduct.selectedImages.length >= _maxImagesPerProduct) {
      await ImageCaptureService.tryDelete(result.file);
      _showSnackBar(
        'Recovered image was skipped because the product already has the maximum number of images.',
      );
      return;
    }

    if (_totalImagesCount() >= _maxTotalImages) {
      await ImageCaptureService.tryDelete(result.file);
      _showSnackBar(
        'Recovered image was skipped because the request already has the maximum number of images.',
      );
      return;
    }

    final int projectedBytes =
        _currentImagesBytes(targetProduct) +
        ImageCaptureService.safeLength(result.file!);
    if (projectedBytes > _maxImageBytesPerProduct) {
      await ImageCaptureService.tryDelete(result.file);
      _showSnackBar(
        'Recovered image is too large. Please remove some images or use a smaller file.',
      );
      return;
    }

    setState(() {
      targetProduct.selectedImages.add(result.file!);
    });
  }

  Future<void> _fetchDeviceTypes() async {
    setState(() => _isDeviceTypeLoading = true);
    try {
      final roleId = await SecureStorageService.getRoleId();
      final deviceTypesUrl = roleId != null && roleId > 0
          ? Uri.parse(
              ApiConstants.devicetype,
            ).replace(queryParameters: {'role_id': roleId.toString()})
          : Uri.parse(ApiConstants.devicetype);
      _logApiCall('getDeviceTypes', 'GET', deviceTypesUrl.toString());
      final response = await ApiService.instance.getDeviceTypes(roleId: roleId);
      if (!mounted) return;

      if (response.success) {
        setState(() {
          _deviceTypes = response.data ?? [];
        });
      } else {
        _showSnackBar(response.message ?? 'Failed to load device types.');
      }
    } catch (_) {
      if (mounted) {
        _showSnackBar('Failed to load device types.');
      }
    } finally {
      if (mounted) {
        setState(() => _isDeviceTypeLoading = false);
      }
    }
  }

  DeviceTypeOption? _findDeviceTypeById(int? id) {
    if (id == null) return null;
    for (final deviceType in _deviceTypes) {
      if (deviceType.id == id) {
        return deviceType;
      }
    }
    return null;
  }

  Future<void> _pickImage(ProductFormModel product) async {
    if (_isPickingImage || _isLoading) return;
    if (_totalImagesCount() >= _maxTotalImages) {
      _showSnackBar('Maximum $_maxTotalImages images allowed in one request.');
      return;
    }
    if (product.selectedImages.length >= _maxImagesPerProduct) {
      _showSnackBar(
        'Maximum $_maxImagesPerProduct images allowed per product.',
      );
      return;
    }

    setState(() => _isPickingImage = true);

    try {
      final result = await ImageCaptureService.pickAndCompressImage(
        source: ImageSource.camera,
        picker: _picker,
        maxBytes: 4 * 1024 * 1024,
      );

      if (!mounted) return;
      if (result.cancelled) return;

      if (result.shouldOpenSettings) {
        await _showPermissionDialog('Camera');
        return;
      }

      if (result.file == null) {
        _showSnackBar(result.message ?? 'Unable to capture image.');
        return;
      }

      final File compressedImage = result.file!;
      final int projectedBytes =
          _currentImagesBytes(product) +
          ImageCaptureService.safeLength(compressedImage);

      if (projectedBytes > _maxImageBytesPerProduct) {
        _showSnackBar(
          'Selected images are too large. Please remove some images or use smaller files.',
        );
        await ImageCaptureService.tryDelete(compressedImage);
        return;
      }

      setState(() {
        product.selectedImages.add(compressedImage);
      });
    } catch (_) {
      if (mounted) {
        _showSnackBar('Failed to add image. Please try again.');
      }
    } finally {
      if (mounted) {
        setState(() => _isPickingImage = false);
      }
    }
  }

  Future<void> _selectDate(
    BuildContext context,
    ProductFormModel product,
  ) async {
    final now = DateTime.now();
    final lastDate = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(const Duration(days: 1));
    final initialDate = lastDate.isAfter(DateTime(2000))
        ? lastDate
        : DateTime(2000);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2000),
      lastDate: lastDate,
    );
    if (!mounted || picked == null) return;
    setState(() {
      product.purchaseDateController.text =
          "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
    });
  }

  void _removeImage(ProductFormModel product, int index) {
    if (index < 0 || index >= product.selectedImages.length) return;
    final File removedImage = product.selectedImages[index];
    setState(() {
      product.selectedImages.removeAt(index);
    });
    unawaited(ImageCaptureService.tryDelete(removedImage));
  }

  void _disposeProduct(ProductFormModel product, {bool deleteImages = true}) {
    if (deleteImages) {
      for (final image in product.selectedImages) {
        unawaited(ImageCaptureService.tryDelete(image));
      }
    }
    product.selectedImages.clear();
    product.dispose();
  }

  void _addProduct() {
    setState(() {
      _products.add(ProductFormModel());
    });
  }

  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) return;

    if (_isAddressLoading) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please wait while we load your addresses.'),
          ),
        );
      }
      return;
    }

    if (_addresses.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please add an address to continue.')),
        );
      }
      await _goToAddressScreen();
      return;
    }

    if (_selectedAddressId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select an address.')),
        );
      }
      return;
    }

    setState(() => _isLoading = true);

    try {
      final customerId = await SecureStorageService.getUserId();
      final roleId = await SecureStorageService.getRoleId();

      if (customerId == null || roleId == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('User session expired. Please login again.'),
            ),
          );
        }
        return;
      }

      final String serviceType =
          (widget.serviceData['service_type'] ?? 'quick_service').toString();
      final int? amcPlanId = widget.serviceData['amc_plan_id'] is int
          ? widget.serviceData['amc_plan_id'] as int
          : int.tryParse('${widget.serviceData['amc_plan_id'] ?? ''}');
      final QuickService? service =
          widget.serviceData['serviceData'] as QuickService?;
      final dynamic rawServiceTypeId = service?.id ?? widget.serviceData['id'];
      final int? serviceTypeId = rawServiceTypeId is int
          ? rawServiceTypeId
          : int.tryParse('${rawServiceTypeId ?? ''}');

      final List<Map<String, dynamic>> productData = _products.map((p) {
        return {
          'name': p.nameController.text.trim(),
          'type': p.selectedDeviceTypeId,
          'device_type_id': p.selectedDeviceTypeId,
          'model_no': p.modelNoController.text.trim(),
          'mac_address': p.macAddressController.text.trim(),
          if (serviceTypeId != null) 'service_type_id': serviceTypeId,
          'purchase_date': p.purchaseDateController.text.trim(),
          'brand': p.brandController.text.trim(),
          'description': p.descriptionController.text.trim(),
          'images': List<File>.from(p.selectedImages),
        };
      }).toList();

      final amount = _tryParseAmount(
        _pickFirstText([
          service?.serviceCharge,
          widget.serviceData['service_charge'],
          widget.serviceData['amount'],
          widget.serviceData['price'],
        ]),
      );
      final serviceTitle = _pickFirstText([
        service?.serviceName,
        widget.serviceData['title'],
        widget.serviceData['name'],
      ], fallback: 'Service Request');

      _preserveSelectedImagesOnDispose = true;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => PaymentScreen(
            serviceTitle: serviceTitle,
            serviceDescription: serviceType,
            serviceAmount: amount,
            serviceQuantity: _products.length,
            pendingServiceRequestData: {
              'service_type': serviceType,
              'amc_plan_id': serviceType == 'amc' ? amcPlanId : null,
              'customer_address_id': _selectedAddressId,
              'mac_address': _primaryMacAddress,
              'products': productData,
            },
          ),
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to submit request. Please try again.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _pickFirstText(List<dynamic> values, {String fallback = ''}) {
    for (final value in values) {
      final text = value?.toString().trim() ?? '';
      if (text.isNotEmpty) {
        return text;
      }
    }
    return fallback;
  }

  double? _tryParseAmount(dynamic raw) {
    if (raw == null) return null;
    final cleaned = raw.toString().replaceAll(RegExp(r'[^0-9.]'), '');
    if (cleaned.isEmpty) return null;
    return double.tryParse(cleaned);
  }

  @override
  void dispose() {
    for (var product in _products) {
      _disposeProduct(product, deleteImages: !_preserveSelectedImagesOnDispose);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final QuickService? service =
        widget.serviceData['serviceData'] as QuickService?;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Quick Service',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        elevation: 0,
      ),
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Service Summary Card
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade200),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 100,
                            height: 80,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Image.asset(
                              widget.serviceData['image'] ??
                                  'assests/computer.png',
                              fit: BoxFit.contain,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  service?.serviceName ??
                                      widget.serviceData['title'] ??
                                      'Windows PC Display Issues',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  service?.diagnosisList?.join(', ') ??
                                      'Visit charge of Rs 159 waived in final bill; spare part/repair cost extra.',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Text(
                                      'Starts at ',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                    Text(
                                      '₹ ${service?.serviceCharge ?? "500"}',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '(with GST)',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Colors.grey.shade400,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: TextButton(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              ServiceDetailScreen(
                                                service: service,
                                                imagePath:
                                                    widget
                                                        .serviceData['image'] ??
                                                    'assests/computer.png',
                                              ),
                                        ),
                                      );
                                    },
                                    child: const Text(
                                      'View Details',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Add Product Button Aligned Right (Below the service summary card)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: _isLoading ? null : _addProduct,
                        icon: const Icon(Icons.add, color: AppColors.primary),
                        label: const Text(
                          'Add Product',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    ..._products.asMap().entries.map((entry) {
                      int index = entry.key;
                      ProductFormModel product = entry.value;
                      return _buildProductForm(product, index);
                    }),

                    const SizedBox(height: 32),
                    _buildLabel('Service Address'),
                    _buildAddressSection(),
                    const SizedBox(height: 16),

                    // Submit Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: (_isFormValid && !_isLoading)
                            ? _submitRequest
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: (_isFormValid && !_isLoading)
                              ? AppColors.primary
                              : Colors.grey.shade400,
                          disabledBackgroundColor: Colors.grey.shade400,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'Submit request',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_isLoading)
              const AppLoadingScreen(
                message: 'Submitting your service request.',
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductForm(ProductFormModel product, int index) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (index > 0) ...[
          const Divider(height: 40, thickness: 1, color: Colors.grey),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Product ${index + 1}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                onPressed: () {
                  setState(() {
                    final removed = _products.removeAt(index);
                    _disposeProduct(removed);
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
        _buildLabel('Product Name'),
        TextFormField(
          controller: product.nameController,
          enabled: !_isLoading,
          decoration: _inputDecoration('Enter product name'),
          onChanged: (val) => setState(() {}),
        ),
        const SizedBox(height: 16),

        _buildLabel('Product Type'),
        DropdownButtonFormField<int>(
          value: _findDeviceTypeById(product.selectedDeviceTypeId)?.id,
          isExpanded: true,
          items: _deviceTypes
              .where((type) => type.id != null)
              .map(
                (type) => DropdownMenuItem<int>(
                  value: type.id,
                  child: Text(type.deviceType, overflow: TextOverflow.ellipsis),
                ),
              )
              .toList(),
          onChanged:
              (_isLoading || _isDeviceTypeLoading || _deviceTypes.isEmpty)
              ? null
              : (value) {
                  final selectedType = _findDeviceTypeById(value);
                  setState(() {
                    product.selectedDeviceTypeId = value;
                    product.typeController.text =
                        selectedType?.deviceType ?? '';
                  });
                },
          decoration: _inputDecoration(
            _isDeviceTypeLoading
                ? 'Loading product types...'
                : 'Select product type',
          ),
        ),
        const SizedBox(height: 16),

        _buildLabel('Product Brand'),
        TextFormField(
          controller: product.brandController,
          enabled: !_isLoading,
          decoration: _inputDecoration('Enter brand'),
          onChanged: (val) => setState(() {}),
        ),
        const SizedBox(height: 16),

        _buildLabel('Model Number'),
        TextFormField(
          controller: product.modelNoController,
          enabled: !_isLoading,
          decoration: _inputDecoration('Enter model number'),
          onChanged: (val) => setState(() {}),
        ),
        const SizedBox(height: 16),

        _buildLabel('MAC Address'),
        TextFormField(
          controller: product.macAddressController,
          enabled: !_isLoading,
          decoration: _inputDecoration('Enter MAC address (optional)'),
          onChanged: (val) => setState(() {}),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                'Please Refer Following Instructions to Find MAC Address of Your System. ',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
              InkWell(
                onTap: _openMacAddressPdf,
                child: const Text(
                  'Download PDF',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.primary,
                    decoration: TextDecoration.underline,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        _buildLabel('Purchase Date'),
        TextFormField(
          controller: product.purchaseDateController,
          readOnly: true,
          enabled: !_isLoading,
          onTap: () => _selectDate(context, product),
          decoration: _inputDecoration('Select Purchase Date').copyWith(
            suffixIcon: const Icon(
              Icons.calendar_today,
              color: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(height: 16),

        _buildLabel('Issue Description'),
        TextFormField(
          controller: product.descriptionController,
          enabled: !_isLoading,
          maxLines: 3,
          decoration: _inputDecoration('Enter issue description'),
          onChanged: (val) => setState(() {}),
        ),
        const SizedBox(height: 16),

        _buildLabel('Images'),
        InkWell(
          onTap: (_isLoading || _isPickingImage)
              ? null
              : () => _pickImage(product),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: const [
                Icon(Icons.camera_alt, color: AppColors.primary),
                SizedBox(width: 12),
                Text(
                  'Add Photos',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                Spacer(),
              ],
            ),
          ),
        ),

        // Image Preview List
        if (product.selectedImages.isNotEmpty) ...[
          const SizedBox(height: 16),
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: product.selectedImages.length,
              itemBuilder: (context, imgIndex) {
                return Stack(
                  children: [
                    Container(
                      margin: const EdgeInsets.only(right: 12),
                      width: 100,
                      height: 100,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: Colors.grey.shade100,
                      ),
                      child: Image.file(
                        product.selectedImages[imgIndex],
                        fit: BoxFit.cover,
                        cacheWidth: 400,
                        cacheHeight: 400,
                        filterQuality: FilterQuality.low,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.broken_image, color: Colors.grey),
                      ),
                    ),
                    Positioned(
                      top: 0,
                      right: 12,
                      child: GestureDetector(
                        onTap: _isLoading
                            ? null
                            : () => _removeImage(product, imgIndex),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _fetchAddresses() async {
    if (_isAddressLoading) return;
    if (!mounted) return;
    setState(() {
      _isAddressLoading = true;
    });

    try {
      final userId = await SecureStorageService.getUserId();
      final roleId = await SecureStorageService.getRoleId();

      if (userId == null || roleId == null) {
        if (!mounted) return;
        setState(() {
          _addresses = [];
          _selectedAddressId = null;
        });
        return;
      }

      final addressesUrl = Uri.parse(ApiConstants.addresses).replace(
        queryParameters: {
          'user_id': userId.toString(),
          'role_id': roleId.toString(),
        },
      );
      _logApiCall('getAddresses', 'GET', addressesUrl.toString());

      final response = await ApiService.instance.getAddresses(
        userId: userId,
        roleId: roleId,
      );

      if (!mounted) return;

      if (response.success && response.data != null) {
        final fetched = response.data!.where((a) => a.id != null).toList();

        int? nextSelectedId = _selectedAddressId;
        final ids = fetched.map((e) => e.id).toSet();

        if (nextSelectedId == null || !ids.contains(nextSelectedId)) {
          final primary = fetched.where((a) => a.isDefault).toList();
          nextSelectedId = (primary.isNotEmpty
              ? primary.first.id
              : (fetched.isNotEmpty ? fetched.first.id : null));
        }

        setState(() {
          _addresses = fetched;
          _selectedAddressId = nextSelectedId;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response.message ?? 'Failed to load addresses'),
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to load addresses. Please try again.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isAddressLoading = false;
        });
      }
    }
  }

  Future<void> _goToAddressScreen() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddressScreen()),
    );
    if (!mounted) return;
    await _fetchAddresses();
  }

  String _formatAddress(AddressModel address) {
    final branch = (address.branchName ?? '').trim();
    final title = branch.isEmpty ? 'Address' : branch;
    final line1 = address.addressLine1.trim();
    final line2 = address.addressLine2.trim();
    final city = address.city.trim();
    final state = address.state.trim();

    final parts = <String>[
      if (line1.isNotEmpty) line1,
      if (line2.isNotEmpty) line2,
      if (city.isNotEmpty) city,
      if (state.isNotEmpty) state,
    ];

    if (parts.isEmpty) return title;
    return '$title - ${parts.join(', ')}';
  }

  Widget _buildAddressSection() {
    if (_isAddressLoading) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: const [
            SizedBox(
              height: 18,
              width: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 12),
            Text('Loading addresses...'),
          ],
        ),
      );
    }

    if (_addresses.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          border: Border.all(color: Colors.grey.shade200),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            const Expanded(
              child: Text('No address found. Please add one to continue.'),
            ),
            const SizedBox(width: 12),
            OutlinedButton.icon(
              onPressed: _isLoading ? null : _goToAddressScreen,
              icon: const Icon(Icons.add_location_alt_outlined),
              label: const Text('Add Address'),
            ),
          ],
        ),
      );
    }

    final dropdownItems = <DropdownMenuItem<int>>[
      ..._addresses.map((address) {
        return DropdownMenuItem<int>(
          value: address.id,
          child: Text(
            _formatAddress(address),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        );
      }),
      const DropdownMenuItem<int>(
        value: _addAddressDropdownValue,
        child: Text('Add Address'),
      ),
    ];

    return DropdownButtonFormField<int>(
      initialValue: _selectedAddressId,
      isExpanded: true,
      items: dropdownItems,
      onChanged: _isLoading
          ? null
          : (value) async {
              if (value == _addAddressDropdownValue) {
                setState(() => _selectedAddressId = null);
                await _goToAddressScreen();
                return;
              }
              setState(() => _selectedAddressId = value);
            },
      validator: (value) {
        if (_addresses.isEmpty) return null;
        if (value == null) return 'Please select an address';
        if (value == _addAddressDropdownValue)
          return 'Please select an address';
        return null;
      },
      decoration: _inputDecoration('Select Address'),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: Colors.black54,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.primary),
      ),
    );
  }

  int _currentImagesBytes(ProductFormModel product) {
    return product.selectedImages.fold<int>(
      0,
      (sum, file) => sum + ImageCaptureService.safeLength(file),
    );
  }

  int _totalImagesCount() {
    return _products.fold<int>(
      0,
      (sum, product) => sum + product.selectedImages.length,
    );
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openMacAddressPdf() async {
    if (!await launchUrl(
      _macAddressPdfUri,
      mode: LaunchMode.externalApplication,
    )) {
      _showSnackBar('Unable to open MAC address instructions PDF.');
    }
  }

  Future<void> _showPermissionDialog(String permissionName) async {
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Permission Required'),
          content: Text(
            '$permissionName permission is required to continue. You can enable it from app settings.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                await openAppSettings();
              },
              child: const Text('Open Settings'),
            ),
          ],
        );
      },
    );
  }
}
