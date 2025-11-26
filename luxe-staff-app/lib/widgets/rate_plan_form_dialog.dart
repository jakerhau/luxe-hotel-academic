import 'package:flutter/material.dart';
import 'package:ho_su_connect/models/rate_plan.dart';
import 'package:ho_su_connect/config/rate_plan_management_config.dart';
// no extra imports

typedef RatePlanSaveCallback = Future<void> Function(RatePlan rp);

class RatePlanFormDialog extends StatefulWidget {
  final RatePlan? ratePlan;
  final RatePlanSaveCallback? onSave;

  const RatePlanFormDialog({Key? key, this.ratePlan, this.onSave})
    : super(key: key);

  @override
  State<RatePlanFormDialog> createState() => _RatePlanFormDialogState();
}

class _RatePlanFormDialogState extends State<RatePlanFormDialog> {
  late TextEditingController _codeCtl;
  late TextEditingController _nameCtl;
  late List<MapEntry<String, String>> _policyEntries;

  @override
  void initState() {
    super.initState();
    _codeCtl = TextEditingController(text: widget.ratePlan?.code ?? '');
    _nameCtl = TextEditingController(text: widget.ratePlan?.name ?? '');
    final policy = widget.ratePlan?.policyJson ?? {};
    _policyEntries = policy.entries
        .map((e) => MapEntry(e.key, e.value?.toString() ?? ''))
        .toList();
    if (_policyEntries.isEmpty) _policyEntries.add(const MapEntry('', ''));
  }

  @override
  void dispose() {
    _codeCtl.dispose();
    _nameCtl.dispose();
    super.dispose();
  }

  void _addPolicyPair() {
    setState(() => _policyEntries.add(const MapEntry('', '')));
  }

  void _removePolicyPair(int index) {
    setState(() {
      _policyEntries.removeAt(index);
      if (_policyEntries.isEmpty) _policyEntries.add(const MapEntry('', ''));
    });
  }

  Future<void> _onSave() async {
    final code = _codeCtl.text.trim();
    final name = _nameCtl.text.trim();
    final Map<String, dynamic> policy = {};
    for (var i = 0; i < _policyEntries.length; i++) {
      final k = _policyEntries[i].key.trim();
      final v = _policyEntries[i].value.trim();
      if (k.isNotEmpty) policy[k] = v;
    }

    final rp = RatePlan(
      id: widget.ratePlan?.id ?? 0,
      hotelId: widget.ratePlan?.hotelId ?? 0,
      code: code,
      name: name,
      policyJson: policy.isEmpty ? null : policy,
    );

    if (widget.onSave != null) await widget.onSave!(rp);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.ratePlan == null
                    ? 'Tạo Rate Plan'
                    : 'Chỉnh sửa Rate Plan',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _codeCtl,
                decoration: const InputDecoration(labelText: 'Mã (code)'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _nameCtl,
                decoration: const InputDecoration(labelText: 'Tên gói giá'),
              ),
              const SizedBox(height: 12),
              const Text(
                'Chính sách (key - value)',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Flexible(
                child: SizedBox(
                  height: 220,
                  child: ListView.builder(
                    itemCount: _policyEntries.length,
                    itemBuilder: (context, idx) {
                      final entry = _policyEntries[idx];
                      return Row(
                        children: [
                          Expanded(
                            flex: 4,
                            child: TextFormField(
                              initialValue: entry.key,
                              decoration: const InputDecoration(
                                hintText: 'Khóa (key)',
                              ),
                              onChanged: (v) => _policyEntries[idx] = MapEntry(
                                v,
                                _policyEntries[idx].value,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 5,
                            child: TextFormField(
                              initialValue: entry.value,
                              decoration: const InputDecoration(
                                hintText: 'Giá trị (value)',
                              ),
                              onChanged: (v) => _policyEntries[idx] = MapEntry(
                                _policyEntries[idx].key,
                                v,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => _removePolicyPair(idx),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: _addPolicyPair,
                    icon: const Icon(Icons.add),
                    label: const Text('Thêm chính sách'),
                  ),
                  Row(
                    children: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text(RatePlanManagementConfig.btnCancel),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: _onSave,
                        child: const Text(RatePlanManagementConfig.btnSave),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
