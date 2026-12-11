import 'package:flutter/material.dart' hide Text;
import 'package:haneen_kids_vod/core/regional/dialect_text.dart';
import 'package:haneen_kids_vod/data/models/parent_account_model.dart';
import 'package:haneen_kids_vod/shared/components/app_state_manager.dart';

/// The 6-digit parent PIN, asked before anything to do with money.
/// Returns true only when the PIN matches the parent account on this device.
Future<bool> askParentPin(
  BuildContext context,
  AppStateManager appState, {
  String reason = '',
}) async {
  final ParentAccount? account = appState.currentAccount;
  if (account == null) return false;
  final TextEditingController pinCtrl = TextEditingController();
  String? err;
  final bool? ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) => AlertDialog(
        title: const Text('بوابة الوالدين'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(reason.isEmpty
                ? 'اكتب رمز الوالدين (٦ أرقام) للمتابعة.'
                : reason),
            const SizedBox(height: 12),
            TextField(
              controller: pinCtrl,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: ParentAccount.kUnifiedParentalPinLength,
              textAlign: TextAlign.center,
              decoration: const InputDecoration(
                hintText: 'أدخل الرمز السري (٦ أرقام)',
                counterText: '',
              ),
            ),
            if (err != null) ...[
              const SizedBox(height: 8),
              Text(err!,
                  style: const TextStyle(color: Colors.redAccent, fontSize: 12)),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              if (account.verifyParentalPin(pinCtrl.text.trim())) {
                Navigator.pop(ctx, true);
              } else {
                setDialogState(() => err = 'الرمز غلط. جرّب تاني.');
              }
            },
            child: const Text('تأكيد'),
          ),
        ],
      ),
    ),
  );
  pinCtrl.dispose();
  return ok ?? false;
}
