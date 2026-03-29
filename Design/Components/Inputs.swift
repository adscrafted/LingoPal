import SwiftUI

// MARK: - Styled Text Field
struct StyledTextField: View {
    let placeholder: String
    @Binding var text: String
    var icon: String?
    var isSecure: Bool = false

    var body: some View {
        HStack(spacing: ThemeSpacing.sm) {
            if let icon = icon {
                Image(systemName: icon)
                    .foregroundColor(ThemeColors.textSecondary)
            }

            if isSecure {
                SecureField(placeholder, text: $text)
            } else {
                TextField(placeholder, text: $text)
            }
        }
        .font(ThemeTypography.body)
        .padding(ThemeSpacing.md)
        .background(ThemeColors.backgroundSecondary)
        .cornerRadius(ThemeRadius.md)
        .overlay(
            RoundedRectangle(cornerRadius: ThemeRadius.md)
                .stroke(ThemeColors.backgroundTertiary, lineWidth: 1)
        )
    }
}

// MARK: - Search Bar
struct SearchBar: View {
    @Binding var text: String
    var placeholder: String = "Search..."
    var onSearch: (() -> Void)?

    @FocusState private var isFocused: Bool

    var body: some View {
        HStack(spacing: ThemeSpacing.sm) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(ThemeColors.textSecondary)

            TextField(placeholder, text: $text)
                .font(ThemeTypography.body)
                .focused($isFocused)
                .submitLabel(.search)
                .onSubmit {
                    onSearch?()
                }

            if !text.isEmpty {
                Button(action: {
                    text = ""
                    HapticFeedback.light()
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(ThemeColors.textTertiary)
                }
            }
        }
        .padding(ThemeSpacing.sm)
        .background(ThemeColors.backgroundSecondary)
        .cornerRadius(ThemeRadius.full)
    }
}

// MARK: - Slider with Labels
struct LabeledSlider: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double
    var unit: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: ThemeSpacing.sm) {
            HStack {
                Text(title)
                    .font(ThemeTypography.label)
                    .foregroundColor(ThemeColors.text)

                Spacer()

                Text("\(Int(value))\(unit)")
                    .font(ThemeTypography.label)
                    .foregroundColor(ThemeColors.primary)
            }

            Slider(value: $value, in: range, step: step)
                .tint(ThemeColors.primary)
        }
    }
}

// MARK: - Toggle with Description
struct DescriptiveToggle: View {
    let title: String
    let description: String
    @Binding var isOn: Bool

    var body: some View {
        HStack(alignment: .top, spacing: ThemeSpacing.md) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(ThemeTypography.headline)
                    .foregroundColor(ThemeColors.text)

                Text(description)
                    .font(ThemeTypography.caption)
                    .foregroundColor(ThemeColors.textSecondary)
            }

            Spacer()

            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(ThemeColors.primary)
        }
        .padding(ThemeSpacing.md)
        .background(ThemeColors.cardBackground)
        .cornerRadius(ThemeRadius.md)
    }
}

// MARK: - Segmented Control
struct StyledSegmentedControl<T: Hashable>: View {
    @Binding var selection: T
    let options: [T]
    let labels: [T: String]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(options, id: \.self) { option in
                Button(action: {
                    HapticFeedback.selection()
                    withAnimation(ThemeAnimation.smooth) {
                        selection = option
                    }
                }) {
                    Text(labels[option] ?? "")
                        .font(ThemeTypography.label)
                        .foregroundColor(selection == option ? .white : ThemeColors.text)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, ThemeSpacing.sm)
                        .background(selection == option ? ThemeColors.primary : Color.clear)
                }
            }
        }
        .background(ThemeColors.backgroundSecondary)
        .cornerRadius(ThemeRadius.md)
    }
}

// MARK: - Previews
#Preview("Inputs") {
    VStack(spacing: 20) {
        StyledTextField(
            placeholder: "Enter your name",
            text: .constant(""),
            icon: "person"
        )

        SearchBar(text: .constant(""))

        LabeledSlider(
            title: "Daily Goal",
            value: .constant(15),
            range: 5...60,
            step: 5,
            unit: " min"
        )

        DescriptiveToggle(
            title: "Daily Reminders",
            description: "Get notified to practice every day",
            isOn: .constant(true)
        )
    }
    .padding()
    .background(ThemeColors.background)
}
