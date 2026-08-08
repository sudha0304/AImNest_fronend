import 'package:flutter/material.dart';

class SearchSection extends StatefulWidget {
  const SearchSection({super.key});

  @override
  State<SearchSection> createState() => _SearchSectionState();
}

class _SearchSectionState extends State<SearchSection> {
  final TextEditingController _searchController = TextEditingController();

  bool _isFocused = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    final bool isDarkMode = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),

      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),

        decoration: BoxDecoration(
          // Theme-aware search container
          color: theme.cardColor,

          borderRadius: BorderRadius.circular(18),

          boxShadow: [
            BoxShadow(
              color: _isFocused
                  ? (isDarkMode
                        ? const Color(0xff6C3BFF).withValues(alpha: 0.30)
                        : Colors.blue.withValues(alpha: 0.18))
                  : Colors.black.withValues(alpha: isDarkMode ? 0.20 : 0.05),

              blurRadius: _isFocused ? 25 : 15,

              spreadRadius: _isFocused ? 2 : 0,

              offset: const Offset(0, 6),
            ),
          ],
        ),

        child: Focus(
          onFocusChange: (value) {
            setState(() {
              _isFocused = value;
            });
          },

          child: TextField(
            controller: _searchController,

            textInputAction: TextInputAction.search,

            style: TextStyle(color: isDarkMode ? Colors.white : Colors.black87),

            decoration: InputDecoration(
              // ==================================================
              // HINT
              // ==================================================
              hintText: 'Search courses, workspace, AI...',

              hintStyle: TextStyle(
                color: isDarkMode ? Colors.grey.shade500 : Colors.grey.shade500,
              ),

              // ==================================================
              // SEARCH ICON
              // ==================================================
              prefixIcon: Icon(
                Icons.search_rounded,

                size: 28,

                color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
              ),

              // ==================================================
              // MICROPHONE
              // ==================================================
              suffixIcon: IconButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Voice Search Coming Soon')),
                  );
                },

                icon: Icon(
                  Icons.mic_none_rounded,

                  size: 26,

                  color: isDarkMode
                      ? Colors.grey.shade400
                      : Colors.grey.shade600,
                ),
              ),

              // ==================================================
              // BORDER
              // ==================================================
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),

                borderSide: BorderSide.none,
              ),

              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),

                borderSide: BorderSide.none,
              ),

              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),

                borderSide: BorderSide(
                  color: isDarkMode ? const Color(0xff8B6CFF) : Colors.blue,

                  width: 1.5,
                ),
              ),

              // ==================================================
              // BACKGROUND
              // ==================================================
              filled: true,

              fillColor: theme.cardColor,

              // ==================================================
              // CONTENT PADDING
              // ==================================================
              contentPadding: const EdgeInsets.symmetric(vertical: 18),
            ),

            // ====================================================
            // SEARCH
            // ====================================================
            onSubmitted: (value) {
              if (value.trim().isEmpty) {
                return;
              }

              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('Searching for "$value"')));
            },
          ),
        ),
      ),
    );
  }
}
