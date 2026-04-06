import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reactive_forms/reactive_forms.dart';
import '../theme/app_text.dart';
import '../theme/app_colors.dart';

/// Form input widget with icon support using reactive forms
/// This widget integrates with reactive_forms package for form management
class FormIconWidget extends StatefulWidget {
  final String formControlName;
  final String label;
  final bool isPassword;
  final Map<String, ValidationMessageFunction>? validationMessages;
  final Widget? prefixIcon;
  final bool showFloatingLabel;
  final bool applyPrefixIconStyle;
  final double? prefixIconSize;
  final EdgeInsetsGeometry? prefixIconPadding;
  final EdgeInsetsGeometry? contentPadding;
  final TextStyle? textStyle;
  final int? maxLines;
  final TextInputType? keyboardType;
  final String? hintText;
  final void Function(AbstractControl)? onChanged;
  final double? borderRadius;
  final String? labelAbove;
  final bool showLabelAbove;
  final bool isRequired;

  const FormIconWidget({
    super.key,
    required this.formControlName,
    required this.label,
    this.isPassword = false,
    this.validationMessages,
    this.prefixIcon,
    this.showFloatingLabel = false,
    this.applyPrefixIconStyle = true,
    this.prefixIconSize,
    this.prefixIconPadding,
    this.contentPadding,
    this.textStyle,
    this.maxLines,
    this.keyboardType,
    this.hintText,
    this.onChanged,
    this.borderRadius,
    this.labelAbove,
    this.showLabelAbove = false,
    this.isRequired = false,
  });

  @override
  State<FormIconWidget> createState() => _FormIconWidgetState();
}

class _FormIconWidgetState extends State<FormIconWidget> {
  bool _obscureText = true;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode()
      ..addListener(() {
        // Rebuild to update label color based on focus state
        setState(() {});
      });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final inputTheme = theme.inputDecorationTheme;
    final form = ReactiveForm.of(context) as FormGroup?;

    // Check if control exists, if not return empty container to avoid error
    if (form == null || !form.controls.containsKey(widget.formControlName)) {
      return const SizedBox.shrink();
    }

    final control = form.control(widget.formControlName);

    final bool hasError = control.invalid == true && control.touched == true;

    final Color focusedColor =
        inputTheme.focusedBorder?.borderSide.color ?? theme.colorScheme.primary;
    final Color errorColor =
        inputTheme.errorBorder?.borderSide.color ?? theme.colorScheme.error;
    final Color focusedErrorColor =
        inputTheme.focusedErrorBorder?.borderSide.color ??
        inputTheme.errorBorder?.borderSide.color ??
        theme.colorScheme.error;

    final Color? defaultLabelColor =
        inputTheme.labelStyle?.color ?? inputTheme.floatingLabelStyle?.color;

    final EdgeInsetsGeometry resolvedContentPadding =
        widget.contentPadding ??
        EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h);

    final TextStyle? resolvedTextStyle =
        widget.textStyle ??
        Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(fontSize: 14.sp, height: 1.25);

    Color? floatingLabelColor;
    if (hasError) {
      floatingLabelColor = _focusNode.hasFocus ? focusedErrorColor : errorColor;
    } else if (_focusNode.hasFocus) {
      floatingLabelColor = focusedColor;
    } else {
      // Valid & not focused: match the base label color instead of primary
      floatingLabelColor = defaultLabelColor;
    }

    Widget? buildPrefixIcon() {
      final icon = widget.prefixIcon;
      if (icon == null) return null;
      if (!widget.applyPrefixIconStyle) return icon;

      final padding =
          widget.prefixIconPadding ??
          EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h);
      final size = widget.prefixIconSize ?? 16.sp;

      return Padding(
        padding: padding,
        child: IconTheme.merge(
          data: IconThemeData(size: size),
          child: icon,
        ),
      );
    }

    return Focus(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top label (if set)
          if (widget.showLabelAbove && widget.labelAbove != null) ...[
            Padding(
              padding: EdgeInsets.only(left: 4.w),
              child: Row(
                children: [
                  Text(
                    widget.labelAbove!,
                    style: AppText.bodySmall(
                      context,
                    ).copyWith(fontWeight: FontWeight.w600),
                  ),
                  if (widget.isRequired) ...[
                    SizedBox(width: 4.w),
                    Text(
                      '*',
                      style: AppText.bodySmall(context).copyWith(
                        color: AppColors.error,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(height: 4.h),
          ],
          ReactiveTextField<String>(
            formControlName: widget.formControlName,
            maxLines: widget.maxLines ?? 1,
            keyboardType: widget.keyboardType,
            obscureText: widget.isPassword ? _obscureText : false,
            validationMessages: widget.validationMessages,
            focusNode: _focusNode,
            style: resolvedTextStyle,
            onChanged: widget.onChanged,
            decoration: InputDecoration(
              contentPadding: resolvedContentPadding,
              labelText: widget.label,
              hintText: widget.hintText,
              floatingLabelBehavior: widget.showFloatingLabel
                  ? FloatingLabelBehavior.auto
                  : FloatingLabelBehavior.never,
              // labelStyle: TextStyle(color: labelColor),
              floatingLabelStyle: floatingLabelColor != null
                  ? TextStyle(color: floatingLabelColor)
                  : null,
              prefixIcon: buildPrefixIcon(),
              suffixIcon: widget.isPassword
                  ? IconButton(
                      padding: EdgeInsets.symmetric(
                        horizontal: 15.w,
                        vertical: 10.h,
                      ),
                      icon: Icon(
                        _obscureText
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: Colors.grey,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscureText = !_obscureText;
                        });
                      },
                    )
                  : null,
              errorStyle: AppText.inputError,
              // Use borderSide from theme but override borderRadius if set
              border: widget.borderRadius != null
                  ? OutlineInputBorder(
                      borderRadius: BorderRadius.circular(widget.borderRadius!),
                      borderSide:
                          inputTheme.border?.borderSide ??
                          const BorderSide(color: AppColors.borderLight),
                    )
                  : null,
              enabledBorder: widget.borderRadius != null
                  ? OutlineInputBorder(
                      borderRadius: BorderRadius.circular(widget.borderRadius!),
                      borderSide:
                          inputTheme.enabledBorder?.borderSide ??
                          const BorderSide(color: AppColors.borderLight),
                    )
                  : null,
              focusedBorder: widget.borderRadius != null
                  ? OutlineInputBorder(
                      borderRadius: BorderRadius.circular(widget.borderRadius!),
                      borderSide:
                          inputTheme.focusedBorder?.borderSide ??
                          BorderSide(color: focusedColor, width: 2),
                    )
                  : null,
              errorBorder: widget.borderRadius != null
                  ? OutlineInputBorder(
                      borderRadius: BorderRadius.circular(widget.borderRadius!),
                      borderSide:
                          inputTheme.errorBorder?.borderSide ??
                          BorderSide(color: errorColor, width: 1.5),
                    )
                  : null,
              focusedErrorBorder: widget.borderRadius != null
                  ? OutlineInputBorder(
                      borderRadius: BorderRadius.circular(widget.borderRadius!),
                      borderSide:
                          inputTheme.focusedErrorBorder?.borderSide ??
                          BorderSide(color: focusedErrorColor, width: 2),
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
