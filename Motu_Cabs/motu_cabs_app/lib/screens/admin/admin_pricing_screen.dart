import 'package:flutter/material.dart';
import '../../data/services/local_pricing_service.dart';

class AdminPricingScreen extends StatefulWidget {
  const AdminPricingScreen({Key? key}) : super(key: key);

  @override
  _AdminPricingScreenState createState() => _AdminPricingScreenState();
}

class _AdminPricingScreenState extends State<AdminPricingScreen> {
  List<Map<String, dynamic>> _configs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadConfigs();
  }

  Future<void> _loadConfigs() async {
    final configs = await LocalPricingService.getConfigs();
    setState(() {
      _configs = configs;
      _isLoading = false;
    });
  }

  void _addOrEditConfig([Map<String, dynamic>? config, int? index]) {
    // Show a dialog or navigate to a form screen
    showDialog(
      context: context,
      builder: (context) => _ConfigDialog(
        config: config,
        onSave: (newConfig) async {
          setState(() => _isLoading = true);
          if (index != null) {
            _configs[index] = newConfig;
          } else {
            _configs.add(newConfig);
          }
          await LocalPricingService.saveConfigs(_configs);
          _loadConfigs();
        },
      ),
    );
  }

  void _deleteConfig(int index) async {
    setState(() {
      _configs.removeAt(index);
    });
    await LocalPricingService.saveConfigs(_configs);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin: Pricing Settings'),
        backgroundColor: Colors.amber,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _configs.length,
              itemBuilder: (context, index) {
                final c = _configs[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    title: Text('${c['vehicleType']} - ${c['tripType']}'),
                    subtitle: Text('Base: ₹${c['baseFare']} | City: ${c['city']} | State: ${c['state']}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _addOrEditConfig(c, index),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteConfig(index),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addOrEditConfig(),
        backgroundColor: Colors.amber,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _ConfigDialog extends StatefulWidget {
  final Map<String, dynamic>? config;
  final Function(Map<String, dynamic>) onSave;

  const _ConfigDialog({Key? key, this.config, required this.onSave}) : super(key: key);

  @override
  __ConfigDialogState createState() => __ConfigDialogState();
}

class __ConfigDialogState extends State<_ConfigDialog> {
  final _formKey = GlobalKey<FormState>();
  
  String _vehicleType = '13 Seater';
  String _tripType = 'Oneway';
  double _baseFare = 6000.0;
  double _includedKm = 300.0;
  double _extraKmRate = 30.0;
  double _perDayFare = 7000.0;
  String _city = '';
  String _state = '';
  String _status = 'Active';
  bool _taxesIncluded = false;
  String _pickupTime = '10:00 AM';
  String _returnTimeLimit = '11:00 PM';
  double _nightCharge = 500.0;

  @override
  void initState() {
    super.initState();
    if (widget.config != null) {
      final c = widget.config!;
      _vehicleType = c['vehicleType'] ?? '13 Seater';
      _tripType = c['tripType'] ?? 'Oneway';
      _baseFare = (c['baseFare'] ?? 6000.0).toDouble();
      _includedKm = (c['includedKm'] ?? 300.0).toDouble();
      _extraKmRate = (c['extraKmRate'] ?? 30.0).toDouble();
      _perDayFare = (c['perDayFare'] ?? 7000.0).toDouble();
      _city = c['city'] ?? '';
      _state = c['state'] ?? '';
      _status = c['status'] ?? 'Active';
      _taxesIncluded = c['taxesIncluded'] ?? false;
      _pickupTime = c['pickupTime'] ?? '10:00 AM';
      _returnTimeLimit = c['returnTimeLimit'] ?? '11:00 PM';
      _nightCharge = (c['nightCharge'] ?? 500.0).toDouble();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.config == null ? 'Add Pricing' : 'Edit Pricing'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: _vehicleType,
                decoration: const InputDecoration(labelText: 'Vehicle Type'),
                items: ['13 Seater', '17 Seater', '25 Seater'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (v) => setState(() => _vehicleType = v!),
              ),
              DropdownButtonFormField<String>(
                value: _tripType,
                decoration: const InputDecoration(labelText: 'Trip Type'),
                items: ['Oneway', 'Roundtrip Same Day', 'Multi-Day Roundtrip'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (v) => setState(() => _tripType = v!),
              ),
              TextFormField(
                initialValue: _city,
                decoration: const InputDecoration(labelText: 'City (Leave empty for default/state)'),
                onSaved: (v) => _city = v ?? '',
              ),
              TextFormField(
                initialValue: _state,
                decoration: const InputDecoration(labelText: 'State (Leave empty for default)'),
                onSaved: (v) => _state = v ?? '',
              ),
              TextFormField(
                initialValue: _baseFare.toString(),
                decoration: const InputDecoration(labelText: 'Base Fare'),
                keyboardType: TextInputType.number,
                onSaved: (v) => _baseFare = double.tryParse(v ?? '') ?? 0,
              ),
              TextFormField(
                initialValue: _includedKm.toString(),
                decoration: const InputDecoration(labelText: 'Included KM'),
                keyboardType: TextInputType.number,
                onSaved: (v) => _includedKm = double.tryParse(v ?? '') ?? 0,
              ),
              TextFormField(
                initialValue: _extraKmRate.toString(),
                decoration: const InputDecoration(labelText: 'Extra KM Rate'),
                keyboardType: TextInputType.number,
                onSaved: (v) => _extraKmRate = double.tryParse(v ?? '') ?? 0,
              ),
              TextFormField(
                initialValue: _perDayFare.toString(),
                decoration: const InputDecoration(labelText: 'Per Day Fare (For Multi-Day)'),
                keyboardType: TextInputType.number,
                onSaved: (v) => _perDayFare = double.tryParse(v ?? '') ?? 0,
              ),
              TextFormField(
                initialValue: _nightCharge.toString(),
                decoration: const InputDecoration(labelText: 'Night Charge'),
                keyboardType: TextInputType.number,
                onSaved: (v) => _nightCharge = double.tryParse(v ?? '') ?? 0,
              ),
              SwitchListTile(
                title: const Text('Taxes Included?'),
                value: _taxesIncluded,
                onChanged: (v) => setState(() => _taxesIncluded = v),
              ),
              DropdownButtonFormField<String>(
                value: _status,
                decoration: const InputDecoration(labelText: 'Status'),
                items: ['Active', 'Inactive'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (v) => setState(() => _status = v!),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () {
            _formKey.currentState!.save();
            widget.onSave({
              'vehicleType': _vehicleType,
              'tripType': _tripType,
              'city': _city,
              'state': _state,
              'baseFare': _baseFare,
              'includedKm': _includedKm,
              'extraKmRate': _extraKmRate,
              'perDayFare': _perDayFare,
              'nightCharge': _nightCharge,
              'taxesIncluded': _taxesIncluded,
              'pickupTime': _pickupTime,
              'returnTimeLimit': _returnTimeLimit,
              'status': _status,
            });
            Navigator.pop(context);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
