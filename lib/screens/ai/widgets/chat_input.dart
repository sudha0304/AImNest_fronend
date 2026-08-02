import 'package:flutter/material.dart';

class ChatInput extends StatefulWidget {
  final Function(String) onSend;

  const ChatInput({
    super.key,
    required this.onSend,
  });

  @override
  State<ChatInput> createState() => _ChatInputState();
}

class _ChatInputState extends State<ChatInput>
    with SingleTickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();

  late final AnimationController _glowController;
  late final Animation<double> _glowAnimation;

  bool _isTyping = false;

  @override
  void initState() {
    super.initState();

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _glowAnimation = Tween<double>(
      begin: 10,
      end: 24,
    ).animate(
      CurvedAnimation(
        parent: _glowController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _glowController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _controller.text.trim();

    if (text.isEmpty) return;

    widget.onSend(text);

    _controller.clear();

    setState(() {
      _isTyping = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _glowController,
      builder: (context, child) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 14,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: const Color(0xffE5E7EB),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xff6C3BFF).withOpacity(.12),
                blurRadius: _isTyping
                    ? 30
                    : _glowAnimation.value,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Column(
            children: [
              TextField(
                controller: _controller,
                minLines: 1,
                maxLines: 5,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _sendMessage(),
                onChanged: (value) {
                  setState(() {
                    _isTyping = value.trim().isNotEmpty;
                  });
                },
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: "Type anything...",
                  hintStyle: TextStyle(
                    color: Colors.grey,
                    fontSize: 17,
                  ),
                ),
              ),

              const SizedBox(height: 10),

              Row(
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(30),
                    onTap: () {},
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: const Color(0xffF4F4F8),
                        borderRadius: BorderRadius.circular(23),
                      ),
                      child: const Icon(
                        Icons.attach_file,
                        color: Color(0xff6C3BFF),
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  InkWell(
                    borderRadius: BorderRadius.circular(30),
                    onTap: () {},
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: const Color(0xffF4F4F8),
                        borderRadius: BorderRadius.circular(23),
                      ),
                      child: const Icon(
                        Icons.image_outlined,
                        color: Color(0xff6C3BFF),
                      ),
                    ),
                  ),

                  const Spacer(),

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
                        _isTyping
                            ? Icons.arrow_upward_rounded
                            : Icons.mic,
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