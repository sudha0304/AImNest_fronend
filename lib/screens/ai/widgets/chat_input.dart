import 'package:flutter/material.dart';

class ChatInput extends StatefulWidget {
  final Function(String) onSend;

  const ChatInput({super.key, required this.onSend});

  @override
  State<ChatInput> createState() => _ChatInputState();
}

class _ChatInputState extends State<ChatInput>
    with SingleTickerProviderStateMixin {
  // ==========================================================
  // TEXT CONTROLLER
  // ==========================================================

  final TextEditingController _controller = TextEditingController();

  // ==========================================================
  // GLOW ANIMATION
  // ==========================================================

  late final AnimationController _glowController;

  late final Animation<double> _glowAnimation;

  bool _isTyping = false;

  // ==========================================================
  // INIT
  // ==========================================================

  @override
  void initState() {
    super.initState();

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _glowAnimation = Tween<double>(begin: 10, end: 24).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );
  }

  // ==========================================================
  // DISPOSE
  // ==========================================================

  @override
  void dispose() {
    _controller.dispose();
    _glowController.dispose();

    super.dispose();
  }

  // ==========================================================
  // SEND MESSAGE
  // ==========================================================

  void _sendMessage() {
    final String text = _controller.text.trim();

    if (text.isEmpty) return;

    widget.onSend(text);

    _controller.clear();

    setState(() {
      _isTyping = false;
    });
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    final bool isDarkMode = theme.brightness == Brightness.dark;

    // ========================================================
    // THEME COLORS
    // ========================================================

    final Color inputBackground = theme.cardColor;

    final Color borderColor = isDarkMode
        ? const Color(0xff303149)
        : const Color(0xffE5E7EB);

    final Color attachmentBackground = isDarkMode
        ? const Color(0xff24253A)
        : const Color(0xffF4F4F8);

    final Color hintColor = isDarkMode
        ? Colors.grey.shade400
        : Colors.grey.shade500;

    return AnimatedBuilder(
      animation: _glowController,

      builder: (context, child) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),

          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),

          decoration: BoxDecoration(
            // =================================================
            // INPUT BACKGROUND
            // =================================================
            color: inputBackground,

            borderRadius: BorderRadius.circular(28),

            // =================================================
            // BORDER
            // =================================================
            border: Border.all(color: borderColor),

            // =================================================
            // GLOW
            // =================================================
            boxShadow: [
              BoxShadow(
                color: const Color(
                  0xff6C3BFF,
                ).withValues(alpha: isDarkMode ? 0.20 : 0.12),

                blurRadius: _isTyping ? 30 : _glowAnimation.value,

                spreadRadius: 1,
              ),
            ],
          ),

          child: Column(
            children: [
              // =================================================
              // TEXT FIELD
              // =================================================
              TextField(
                controller: _controller,

                minLines: 1,

                maxLines: 5,

                textInputAction: TextInputAction.send,

                onSubmitted: (_) {
                  _sendMessage();
                },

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
                  border: InputBorder.none,

                  hintText: 'Type anything...',

                  hintStyle: TextStyle(color: hintColor, fontSize: 17),
                ),
              ),

              const SizedBox(height: 10),

              // =================================================
              // ACTION ROW
              // =================================================
              Row(
                children: [
                  // =============================================
                  // ATTACH FILE
                  // =============================================
                  InkWell(
                    borderRadius: BorderRadius.circular(30),

                    onTap: () {},

                    child: Container(
                      width: 46,
                      height: 46,

                      decoration: BoxDecoration(
                        color: attachmentBackground,

                        borderRadius: BorderRadius.circular(23),
                      ),

                      child: const Icon(
                        Icons.attach_file,
                        color: Color(0xff6C3BFF),
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  // =============================================
                  // IMAGE
                  // =============================================
                  InkWell(
                    borderRadius: BorderRadius.circular(30),

                    onTap: () {},

                    child: Container(
                      width: 46,
                      height: 46,

                      decoration: BoxDecoration(
                        color: attachmentBackground,

                        borderRadius: BorderRadius.circular(23),
                      ),

                      child: const Icon(
                        Icons.image_outlined,
                        color: Color(0xff6C3BFF),
                      ),
                    ),
                  ),

                  const Spacer(),

                  // =============================================
                  // SEND / MICROPHONE
                  // =============================================
                  InkWell(
                    borderRadius: BorderRadius.circular(30),

                    onTap: _sendMessage,

                    child: Container(
                      width: 56,
                      height: 56,

                      decoration: const BoxDecoration(
                        color: Color(0xff6C3BFF),

                        shape: BoxShape.circle,
                      ),

                      child: Icon(
                        _isTyping ? Icons.arrow_upward_rounded : Icons.mic,

                        color: Colors.white,

                        size: 28,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
