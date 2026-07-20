import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../domain/entities/trip_plan_entity.dart';
import '../providers/planner_provider.dart';

/// The "AI Trip Planner" input form: destination, dates, budget,
/// travelers, interests, and travel style, ending in a Generate Plan CTA
/// that produces a full itinerary via [PlannerController].
class TripPlannerScreen extends ConsumerStatefulWidget {
  const TripPlannerScreen({super.key});

  @override
  ConsumerState<TripPlannerScreen> createState() => _TripPlannerScreenState();
}

class _TripPlannerScreenState extends ConsumerState<TripPlannerScreen> {
  final _destinationController = TextEditingController();
  final _budgetController = TextEditingController();
  DateTime? _startDate;
  DateTime? _endDate;
  int _travelers = 1;
  String _travelStyle = AppConstants.travelStyles.first;
  final Set<String> _selectedInterests = {};

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      initialDateRange: _startDate != null && _endDate != null
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : null,
    );
    if (range != null) {
      setState(() {
        _startDate = range.start;
        _endDate = range.end;
      });
    }
  }

  Future<void> _generate() async {
    if (_destinationController.text.trim().isEmpty || _startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in destination and travel dates.')),
      );
      return;
    }
    final budget = double.tryParse(_budgetController.text.trim()) ?? 1000;

    await ref.read(plannerControllerProvider.notifier).generate(
          TripRequest(
            destination: _destinationController.text.trim(),
            startDate: _startDate!,
            endDate: _endDate!,
            budget: budget,
            travelers: _travelers,
            interests: _selectedInterests.toList(),
            travelStyle: _travelStyle,
          ),
        );

    if (mounted) context.push('/planner/itinerary');
  }

  @override
  Widget build(BuildContext context) {
    final plannerState = ref.watch(plannerControllerProvider);
    final dateFormat = DateFormat('MMM d');

    return Scaffold(
      appBar: AppBar(title: const Text('AI Trip Planner')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tell us about your trip',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 4),
              Text(
                "Travixa's AI will build a full itinerary, budget, and recommendations.",
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              AppTextField(
                label: 'Destination',
                controller: _destinationController,
                prefixIcon: Icons.location_on_outlined,
              ),
              const SizedBox(height: 16),
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: _pickDateRange,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Travel Dates',
                    prefixIcon: Icon(Icons.calendar_today_outlined, size: 20),
                  ),
                  child: Text(
                    _startDate == null
                        ? 'Select dates'
                        : '${dateFormat.format(_startDate!)} — ${dateFormat.format(_endDate!)}',
                  ),
                ),
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Budget (USD)',
                controller: _budgetController,
                prefixIcon: Icons.account_balance_wallet_outlined,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: Text('Travelers', style: Theme.of(context).textTheme.titleMedium)),
                  IconButton(
                    onPressed: () => setState(() => _travelers = (_travelers - 1).clamp(1, 20)),
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text('$_travelers', style: Theme.of(context).textTheme.titleLarge),
                  IconButton(
                    onPressed: () => setState(() => _travelers = (_travelers + 1).clamp(1, 20)),
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text('Travel Style', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AppConstants.travelStyles.map((style) {
                  final selected = _travelStyle == style;
                  return ChoiceChip(
                    label: Text(style),
                    selected: selected,
                    onSelected: (_) => setState(() => _travelStyle = style),
                    selectedColor: AppColors.primaryGold,
                    labelStyle: TextStyle(color: selected ? AppColors.deepTeal : null),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              Text('Interests', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AppConstants.interestTags.map((interest) {
                  final selected = _selectedInterests.contains(interest);
                  return FilterChip(
                    label: Text(interest),
                    selected: selected,
                    onSelected: (val) => setState(() {
                      if (val) {
                        _selectedInterests.add(interest);
                      } else {
                        _selectedInterests.remove(interest);
                      }
                    }),
                    selectedColor: AppColors.primaryGold,
                    labelStyle: TextStyle(color: selected ? AppColors.deepTeal : null),
                  );
                }).toList(),
              ),
              const SizedBox(height: 32),
              PrimaryButton(
                label: 'Generate Plan',
                icon: Icons.auto_awesome_rounded,
                isLoading: plannerState.isLoading,
                onPressed: _generate,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
