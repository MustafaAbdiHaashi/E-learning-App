import 'package:flutter/material.dart';
import '../../widgets/course_image.dart';
import '../../theme/app_theme.dart';
import '../../models/course.dart';
import 'payment_confirm_screen.dart';

class PaymentScreen extends StatefulWidget {
  final Course course;

  const PaymentScreen({
    super.key,
    required this.course,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String? _selectedProvider;

  final List<PaymentProvider> _providers = [
    PaymentProvider(
      id: 'be',
      name: 'BE',
      icon: '🏦',
      description: 'abdiwahab',
    ),
    PaymentProvider(
      id: 'hormuud',
      name: 'Hormuud',
      icon: '💳',
      description: 'Pay with Hormuud EVC Plus',
    ),
    PaymentProvider(
      id: 'edahab',
      name: 'eDahab',
      icon: '📱',
      description: 'Pay with eDahab Wallet',
    ),
    PaymentProvider(
      id: 'sahal',
      name: 'Sahal',
      icon: '💰',
      description: 'Pay with Sahal Service',
    ),
    PaymentProvider(
      id: 'card',
      name: 'Credit Card',
      icon: '💳',
      description: 'Pay with Visa or Mastercard',
    ),
  ];

  void _proceedToPayment() {
    if (_selectedProvider != null) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PaymentConfirmScreen(
            course: widget.course,
            provider: _selectedProvider!,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Payment Method'),
      ),
      body: Column(
        children: [
          // Course Summary Card
          Card(
            margin: const EdgeInsets.all(AppTheme.spacingL),
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacingM),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(AppTheme.radiusM),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppTheme.radiusM),
                      child: CourseImage(
                        thumbnail: widget.course.thumbnail,
                        iconSize: 28,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.course.title,
                          style: AppTheme.bodyLarge.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.course.instructor,
                          style: AppTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Payment Providers
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spacingL,
              ),
              itemCount: _providers.length,
              itemBuilder: (context, index) {
                final provider = _providers[index];
                final isSelected = _selectedProvider == provider.id;

                if (provider.id == 'be') {
                  return Card(
                    elevation: isSelected ? 4 : 1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusL),
                      side: BorderSide(
                        color: isSelected
                            ? AppTheme.primaryColor
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    margin: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      onTap: () =>
                          setState(() => _selectedProvider = provider.id),
                      borderRadius: BorderRadius.circular(AppTheme.radiusL),
                      child: Padding(
                        padding: const EdgeInsets.all(AppTheme.spacingM),
                        child: Row(
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: AppTheme.surfaceColor,
                                borderRadius:
                                    BorderRadius.circular(AppTheme.radiusM),
                              ),
                              child: const Center(
                                child: Text('🇸🇴',
                                    style: TextStyle(fontSize: 32)),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    provider.name,
                                    style: AppTheme.heading3,
                                  ),
                                  Text(
                                    provider.description,
                                    style: AppTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            if (isSelected)
                              const Icon(Icons.check_circle,
                                  color: AppTheme.primaryColor)
                          ],
                        ),
                      ),
                    ),
                  );
                }

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusL),
                    side: BorderSide(
                      color: isSelected
                          ? AppTheme.primaryColor
                          : Colors.grey.shade200,
                      width: 1,
                    ),
                  ),
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _selectedProvider = provider.id;
                      });
                    },
                    borderRadius: BorderRadius.circular(AppTheme.radiusL),
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.spacingM),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: AppTheme.surfaceColor,
                              borderRadius:
                                  BorderRadius.circular(AppTheme.radiusM),
                            ),
                            child: Center(
                              child: Text(
                                provider.icon,
                                style: const TextStyle(fontSize: 24),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  provider.name,
                                  style: AppTheme.bodyLarge.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  provider.description,
                                  style: AppTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Radio<String>(
                            value: provider.id,
                            groupValue: _selectedProvider,
                            onChanged: (value) {
                              setState(() {
                                _selectedProvider = value;
                              });
                            },
                            activeColor: AppTheme.primaryColor,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(AppTheme.spacingL),
        decoration: BoxDecoration(
          color: AppTheme.cardColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Amount',
                  style: AppTheme.bodyLarge,
                ),
                Text(
                  '\$${widget.course.price.toStringAsFixed(2)}',
                  style: AppTheme.heading2.copyWith(
                    color: AppTheme.primaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingM),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _selectedProvider != null ? _proceedToPayment : null,
                child: const Text('Continue to Payment'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PaymentProvider {
  final String id;
  final String name;
  final String icon;
  final String description;

  PaymentProvider({
    required this.id,
    required this.name,
    required this.icon,
    required this.description,
  });
}
