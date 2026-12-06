#if SCREENSHOTS
import SwiftUI

/*------------------------------lock-screen-----------------------------------*/

/// A composed lock screen: wallpaper, date, clock, and the app's real accessory widget views for 学. It is not a capture of the system lock screen.
struct ScreenshotLockScreen: View {
    private let content = DailyKanjiWidgetEntry.Content.today(.sample)
    private let dateLine: String = {
        let clock = FixedDayProvider()
        return clock.format(clock.now, "EEE MMM d")
    }()

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.11, green: 0.13, blue: 0.27), Color(red: 0.52, green: 0.22, blue: 0.30)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: LayoutTokens.space8) {
                HStack(spacing: LayoutTokens.space8) {
                    Text(dateLine)
                    AccessoryInlineWidgetView(content: content)
                }
                .font(.uiText(size: 17, weight: .medium))
                Text("9:41")
                    .font(.system(size: 108, weight: .semibold, design: .rounded))
                widgets
                    .padding(.top, LayoutTokens.space24)
                Spacer()
            }
            .foregroundStyle(.white)
            .padding(.top, 96)
        }
        .preferredColorScheme(.dark)
    }

    private var widgets: some View {
        HStack(spacing: LayoutTokens.space8) {
            AccessoryRectangularWidgetView(content: content)
                .padding(.horizontal, LayoutTokens.space12)
                .frame(width: 172, height: 76)
                .background(.white.opacity(0.18), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            AccessoryCircularWidgetView(content: content)
                .frame(width: 76, height: 76)
                .background(.white.opacity(0.18), in: Circle())
        }
    }
}
#endif
