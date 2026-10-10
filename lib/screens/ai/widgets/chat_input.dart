import 'package:flutter/material.dart';

class ChatInput extends StatefulWidget {
  final Function(String) onSend;

  const ChatInput({super.key, required this.onSend});

  @override
  State<ChatInput> createState() => _ChatInputState();
}

class _ChatInputState extends State<ChatInput>
    with SingleTickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();

  late final AnimationController _glowController;
  late final Animation<double> _glowAnimation;

  bool _isTyping = false;

  static const Color _primaryColor = Color(0xFF6C3BFF);

  @override
  void initState() {
    super.initState();

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _glowAnimation = Tween<double>(begin: 8, end: 16).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _glowController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final String message = _controller.text.trim();

    if (message.isEmpty) return;

    widget.onSend(message);
    _controller.clear();

    setState(() {
      _isTyping = false;
    });
  }

  void _showAttachmentOptions() {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
          decoration: BoxDecoration(
            color: isDarkMode ? const Color(0xFF17182B) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(
              color: isDarkMode
                  ? const Color(0xFF454064)
                  : const Color(0xFFE5E0F7),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade500,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  'Add to your message',
                  style: TextStyle(
                    color: isDarkMode ? Colors.white : Colors.black87,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    _buildAttachmentOption(
                      icon: Icons.camera_alt_rounded,
                      label: 'Camera',
                      color: const Color(0xFF6C3BFF),
                      isDarkMode: isDarkMode,
                      onTap: () {
                        Navigator.pop(sheetContext);
                        _showComingSoon('Camera');
                      },
                    ),
                    _buildAttachmentOption(
                      icon: Icons.photo_library_rounded,
                      label: 'Gallery',
                      color: const Color(0xFF2196F3),
                      isDarkMode: isDarkMode,
                      onTap: () {
                        Navigator.pop(sheetContext);
                        _showComingSoon('Gallery');
                      },
                    ),
                    _buildAttachmentOption(
                      icon: Icons.insert_drive_file_rounded,
                      label: 'File',
                      color: const Color(0xFFFF9800),
                      isDarkMode: isDarkMode,
                      onTap: () {
                        Navigator.pop(sheetContext);
                        _showComingSoon('File');
                      },
                    ),
                    _buildAttachmentOption(
                      icon: Icons.link_rounded,
                      label: 'Link',
                      color: const Color(0xFF009688),
                      isDarkMode: isDarkMode,
                      onTap: () {
                        Navigator.pop(sheetContext);
                        _showComingSoon('Link');
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAttachmentOption({
    required IconData icon,
    required String label,
    required Color color,
    required bool isDarkMode,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(icon, color: color, size: 27),
              ),
              const SizedBox(height: 9),
              Text(
                label,
                style: TextStyle(
                  color: isDarkMode ? Colors.white : Colors.black87,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showComingSoon(String option) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$option attachment will be available soon.'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDarkMode = theme.brightness == Brightness.dark;

    final Color hintColor = isDarkMode
        ? Colors.grey.shade400
        : Colors.grey.shade500;

    final Color backgroundColor = isDarkMode
        ? const Color(0xFF17182B)
        : Colors.white;

    final Color borderColor = isDarkMode
        ? const Color(0xFF454064)
        : const Color(0xFFE5E0F7);

    return AnimatedBuilder(
      animation: _glowController,
      builder: (context, child) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(36),
            border: Border.all(
              color: _isTyping ? const Color(0xFF8B5CFF) : borderColor,
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: _primaryColor.withValues(
                  alpha: isDarkMode ? 0.16 : 0.09,
                ),
                blurRadius: _isTyping ? 20 : _glowAnimation.value,
                spreadRadius: 0.5,
              ),
            ],
          ),
          child: Row(
            children: [
              // PLUS BUTTON
              Material(
                color: isDarkMode
                    ? const Color(0xFF292A42)
                    : const Color(0xFFF0EDFA),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: _showAttachmentOptions,
                  child: SizedBox(
                    width: 44,
                    height: 44,
                    child: Icon(
                      Icons.add_rounded,
                      size: 28,
                      color: isDarkMode ? Colors.white : _primaryColor,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 10),

              // MESSAGE INPUT
              Expanded(
                child: TextField(
                  controller: _controller,
                  minLines: 1,
                  maxLines: 4,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _sendMessage(),
                  onChanged: (value) {
                    setState(() {
                      _isTyping = value.trim().isNotEmpty;
                    });
                  },
                  style: TextStyle(
                    color: isDarkMode ? Colors.white : Colors.black87,
                    fontSize: 16,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Type a message...',
                    hintStyle: TextStyle(color: hintColor, fontSize: 15),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 11),
                  ),
                ),
              ),

              const SizedBox(width: 8),

              // SEND / MICROPHONE BUTTON
              Material(
                color: _primaryColor,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: _isTyping ? _sendMessage : null,
                  child: SizedBox(
                    width: 46,
                    height: 46,
                    child: Icon(
                      _isTyping ? Icons.send_rounded : Icons.mic_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
