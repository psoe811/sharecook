import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sharecook/shared/constants.dart';

class StepsEditor extends StatefulWidget {
  final List<String> initialSteps;
  final void Function(List<String>) onChanged;
  final bool validate; 
  final String? errorText; 

  const StepsEditor({
    super.key, 
    this.initialSteps = const [],
    required this.onChanged,
    this.validate = false,
    this.errorText,
  });

  @override
  State<StepsEditor> createState() => _StepsEditorState();
}

class _StepsEditorState extends State<StepsEditor> {
  late List<String> _steps;
  final controller = TextEditingController();

   @override
  void initState() {
    super.initState();
    // Initializing steps from initialSteps
    _steps = List<String>.from(widget.initialSteps);
  }

  @override
  void didUpdateWidget(StepsEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Update steps if initialSteps has changed
    if (widget.initialSteps != oldWidget.initialSteps) {
      setState(() {
        _steps = List<String>.from(widget.initialSteps);
      });
    }
  }

  void _addStep() {
    final text = controller.text.trim();
    if (text.isEmpty) return;

    setState(() => _steps.add(text));
    controller.clear();
    widget.onChanged(_steps);
  }

  void _editStep(int index) {
    final ctrl = TextEditingController(text: _steps[index]);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Schritt bearbeiten"),
        content: TextField(
          controller: ctrl,
          maxLines: 4,
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Abbrechen"),
          ),
          ElevatedButton(
            onPressed: () {
              final newText = ctrl.text.trim();
              if (newText.isNotEmpty) {
                setState(() => _steps[index] = newText);
                widget.onChanged(_steps);
              }
              if (mounted) Navigator.pop(context);
            },
            child: const Text("Speichern"),
          ),
        ],
      ),
    );
  }

  void _deleteStep(int index) {
    setState(() => _steps.removeAt(index));
    widget.onChanged(_steps);
  }

  bool get _hasError => widget.validate && _steps.isEmpty;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// HEADER
        Row(
          children: [
            SvgPicture.network(
              "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/frying-pan-svgrepo-com.svg", 
              width: 24, 
              height: 24,
            ),
            const SizedBox(width: 8),
            const Text(
              "Zubereitung",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),

        const SizedBox(height: 12),

        if (_hasError)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              widget.errorText ?? "Bitte fügen Sie mindestens einen Schritt hinzu",
              style: TextStyle(
                fontSize: 14,
                color: primaryOrange,
              ),
            ),
          ),

        /// LIST
        ReorderableListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          onReorder: (oldIndex, newIndex) {
            if (newIndex > oldIndex) newIndex--;

            setState(() {
              final step = _steps.removeAt(oldIndex);
              _steps.insert(newIndex, step);
            });

            widget.onChanged(_steps);
          },
          children: [
            for (int i = 0; i < _steps.length; i++)
              Container(
                 key: ValueKey("step_${_steps[i]}_$i"), 
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  border: _hasError 
                    ? Border(
                        bottom: BorderSide(color: primaryOrange, width: 2),
                      )
                    : null,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "Schritt ${i + 1}",
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _steps[i],
                            style: const TextStyle(
                              fontSize: 15,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () => _editStep(i),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () => _deleteStep(i),
                    ),
                    const SizedBox(width: 5),
                    const Icon(Icons.drag_handle),
                  ],
                ),
              ),
          ],
        ),

        const SizedBox(height: 20),

        /// INPUT
        Text(
          "Schritt ${_steps.length + 1}",
          style: TextStyle(
            color: _hasError ? primaryOrange : Colors.black,
          ),
        ),
        const SizedBox(height: 6),

        Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: "Was passiert in diesem Schritt?",
                  filled: true,
                  fillColor: const Color(0xFFFFF9F2),
                  border: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: _hasError ? primaryOrange : Colors.grey,
                      width: _hasError ? 1.5 : 1,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: _hasError ? primaryOrange : Colors.grey,
                      width: _hasError ? 1.5 : 1,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: _hasError ? Colors.red : Colors.blue,
                      width: _hasError ? 1.5 : 1,
                    ),
                  ),
                ),
                maxLines: 3,
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: Icon(
                Icons.add_circle, 
                color: primaryOrange ,
                size: 28,
              ),
              onPressed: _addStep,
            ),
          ],
        ),

        const SizedBox(height: 30),
      ],
    );
  }
}

class StepsFormField extends FormField<List<String>> {
  StepsFormField({
    super.key,
    List<String> initialValue = const [],
    required void Function(List<String>) onChanged,
    super.validator,
    super.autovalidateMode = AutovalidateMode.onUserInteraction,
  }) : super(
          initialValue: initialValue,
          builder: (FormFieldState<List<String>> field) {
            return StepsEditor(
              initialSteps: field.value ?? [],
              validate: field.hasError,
              errorText: field.errorText,
              onChanged: (steps) {
                field.didChange(steps);
                onChanged(steps);
              },
            );
          },
        );
}
