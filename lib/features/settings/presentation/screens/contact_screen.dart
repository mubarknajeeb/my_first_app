import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/config/app_info.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/external_launcher.dart';
import '../../../../core/widgets/rtl_responsive_container.dart';

/// Developer contact screen with direct channels, copy helpers, and a feedback composer.
class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final TextEditingController _messageController = TextEditingController();
  String _topic = 'اقتراح ميزة ✨';
  String? _messageError;

  static const List<String> _topics = [
    'اقتراح ميزة ✨',
    'الإبلاغ عن مشكلة 🐞',
    'تواصل عام 💬',
  ];

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _showSnack(String message) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _copyValue(String label, String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    _showSnack('تم نسخ $label إلى الحافظة');
  }

  Future<void> _openChannel({
    required String label,
    required String uri,
    required String copyValue,
  }) async {
    final launched = await ExternalLauncher.openOrCopy(
      uri,
      copyValue: copyValue,
    );
    if (launched) {
      _showSnack('تم فتح $label');
    } else {
      _showSnack('تم نسخ $label إلى الحافظة: $copyValue');
    }
  }

  Future<void> _sendFeedback({required bool viaEmail}) async {
    final body = _messageController.text.trim();
    if (body.isEmpty) {
      setState(() => _messageError = 'الرجاء كتابة رسالتك أولاً');
      return;
    }

    final formatted = 'الموضوع: $_topic\n'
        'التطبيق: ${AppInfo.appName} v${AppInfo.version}\n\n'
        '$body';

    if (!viaEmail) {
      await Clipboard.setData(ClipboardData(text: formatted));
      _showSnack('تم نسخ الرسالة مع تفاصيل التطبيق إلى الحافظة');
      return;
    }

    final mailUri = Uri(
      scheme: 'mailto',
      path: AppInfo.email,
      queryParameters: {
        'subject': '${AppInfo.appName} - $_topic',
        'body': formatted,
      },
    ).toString();

    final launched = await ExternalLauncher.openOrCopy(
      mailUri,
      copyValue: formatted,
    );
    if (launched) {
      _showSnack('تم فتح تطبيق البريد لإرسال رسالتك');
    } else {
      _showSnack('تم نسخ رسالتك للبريد (${AppInfo.email})');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;
    final cardColor = isDark ? AppColors.cardDark : AppColors.cardLight;
    final textColor = isDark ? AppColors.textDark : AppColors.textLight;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('تواصل معي'),
          centerTitle: true,
        ),
        body: RtlResponsiveContainer(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                    colors: [
                      primary,
                      AppColors.resolveHeaderEnd(primary.toARGB32(), isDark),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.white.withAlpha(50),
                      child: const Icon(
                        Icons.person_rounded,
                        color: Colors.white,
                        size: 34,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            AppInfo.developerName,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            AppInfo.developerRole,
                            style: TextStyle(
                              color: Colors.white.withAlpha(220),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            AppInfo.developerBio,
                            style: TextStyle(
                              color: Colors.white.withAlpha(200),
                              fontSize: 12,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(isDark ? 64 : 18),
                      blurRadius: 12,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Material(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(20),
                  clipBehavior: Clip.antiAlias,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(
                      'قنوات التواصل المباشر',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _ContactChannelTile(
                      icon: Icons.email_rounded,
                      color: primary,
                      title: 'البريد الإلكتروني',
                      subtitle: AppInfo.email,
                      textColor: textColor,
                      onOpen: () => _openChannel(
                        label: 'البريد الإلكتروني',
                        uri: 'mailto:${AppInfo.email}',
                        copyValue: AppInfo.email,
                      ),
                      onCopy: () =>
                          _copyValue('البريد الإلكتروني', AppInfo.email),
                    ),
                    const Divider(height: 1),
                    _ContactChannelTile(
                      icon: Icons.code_rounded,
                      color: AppColors.categoryWork,
                      title: 'GitHub',
                      subtitle: AppInfo.githubHandle,
                      textColor: textColor,
                      onOpen: () => _openChannel(
                        label: 'GitHub',
                        uri: AppInfo.githubUrl,
                        copyValue: AppInfo.githubUrl,
                      ),
                      onCopy: () => _copyValue('رابط GitHub', AppInfo.githubUrl),
                    ),
                    const Divider(height: 1),
                    _ContactChannelTile(
                      icon: Icons.chat_rounded,
                      color: AppColors.priorityLow,
                      title: 'واتساب',
                      subtitle: AppInfo.whatsappDisplay,
                      textColor: textColor,
                      onOpen: () => _openChannel(
                        label: 'واتساب',
                        uri: AppInfo.whatsappUrl,
                        copyValue: AppInfo.whatsappDisplay,
                      ),
                      onCopy: () =>
                          _copyValue('رقم واتساب', AppInfo.whatsappDisplay),
                    ),
                    const Divider(height: 1),
                    _ContactChannelTile(
                      icon: Icons.send_rounded,
                      color: AppColors.categoryStudy,
                      title: 'تيليجرام',
                      subtitle: AppInfo.telegramHandle,
                      textColor: textColor,
                      onOpen: () => _openChannel(
                        label: 'تيليجرام',
                        uri: AppInfo.telegramUrl,
                        copyValue: AppInfo.telegramUrl,
                      ),
                      onCopy: () =>
                          _copyValue('معرف تيليجرام', AppInfo.telegramUrl),
                    ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(isDark ? 64 : 18),
                      blurRadius: 12,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'أرسل اقتراحاً أو ملاحظة ✉️',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _topics.map((topic) {
                        final selected = _topic == topic;
                        return ChoiceChip(
                          label: Text(
                            topic,
                            style: TextStyle(
                              color: selected ? Colors.white : null,
                              fontWeight: selected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              fontSize: 12,
                            ),
                          ),
                          selected: selected,
                          selectedColor: primary,
                          onSelected: (_) => setState(() => _topic = topic),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _messageController,
                      textDirection: TextDirection.rtl,
                      maxLines: 4,
                      style: TextStyle(color: textColor),
                      onChanged: (_) {
                        if (_messageError != null) {
                          setState(() => _messageError = null);
                        }
                      },
                      decoration: InputDecoration(
                        labelText: 'رسالتك',
                        hintText: 'اكتب فكرتك، ملاحظتك، أو تفاصيل المشكلة...',
                        hintTextDirection: TextDirection.rtl,
                        errorText: _messageError,
                        filled: true,
                        fillColor: isDark
                            ? Colors.white.withAlpha(18)
                            : Colors.grey.shade50,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _sendFeedback(viaEmail: true),
                            icon: const Icon(Icons.send_rounded, size: 18),
                            label: const Text('إرسال بالبريد'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _sendFeedback(viaEmail: false),
                            icon: const Icon(Icons.copy_rounded, size: 18),
                            label: const Text('نسخ الرسالة'),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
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
      ),
    );
  }
}

class _ContactChannelTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final Color textColor;
  final VoidCallback onOpen;
  final VoidCallback onCopy;

  const _ContactChannelTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.textColor,
    required this.onOpen,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: color.withAlpha(32),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: textColor.withAlpha(140),
          fontSize: 12,
        ),
      ),
      onTap: onOpen,
      trailing: IconButton(
        icon: Icon(Icons.copy_rounded, size: 18, color: color),
        tooltip: 'نسخ $title',
        onPressed: onCopy,
      ),
    );
  }
}
