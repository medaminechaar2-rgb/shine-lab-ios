import SwiftUI

private let mint = Color(red: 0.35, green: 0.96, blue: 0.76)
private let bg = Color(red: 0.025, green: 0.045, blue: 0.055)
private let panel = Color(red: 0.065, green: 0.095, blue: 0.11)
private let muted = Color(red: 0.58, green: 0.68, blue: 0.70)

struct ContentView: View {
    @State private var tab = 0
    @State private var connected = false
    @State private var autoConnect = true
    @State private var stayBackground = false
    @State private var legacyVideo = false
    @State private var sizeChoice = "More map · smaller controls"
    @State private var language = "Français"
    @State private var showLanguage = false
    @State private var showHelp = false

    var body: some View {
        ZStack {
            bg.ignoresSafeArea()
            VStack(spacing: 0) {
                header
                Group {
                    switch tab {
                    case 0: ConnectView(connected: $connected)
                    case 1: SessionsView()
                    default: SettingsView(legacyVideo: $legacyVideo, sizeChoice: $sizeChoice,
                                          autoConnect: $autoConnect, stayBackground: $stayBackground,
                                          language: $language, showLanguage: $showLanguage)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                bottomBar
            }
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showLanguage) {
            LanguageSheet(selection: $language)
                .presentationDetents([.height(330)])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showHelp) {
            HelpSheet().presentationDetents([.medium])
        }
    }

    private var header: some View {
        HStack(spacing: 8) {
            Image(systemName: "triangle.fill").font(.system(size: 13, weight: .black)).foregroundStyle(mint)
            Text("Shine Lab Next").font(.system(size: 16, weight: .semibold))
            Spacer()
            Button { showHelp = true } label: {
                Image(systemName: "questionmark.circle").font(.system(size: 17)).foregroundStyle(muted)
            }
        }
        .padding(.horizontal, 20).padding(.top, 12).padding(.bottom, 10)
    }

    private var bottomBar: some View {
        HStack(spacing: 0) {
            tabButton("Connect", icon: "car.front.fill", index: 0)
            tabButton("Sessions", icon: "chart.bar.fill", index: 1)
            tabButton("Settings", icon: "slider.horizontal.3", index: 2)
        }
        .padding(.top, 9).padding(.bottom, 5)
        .background(Color.black.opacity(0.32))
    }

    private func tabButton(_ title: String, icon: String, index: Int) -> some View {
        Button { tab = index } label: {
            VStack(spacing: 5) {
                Image(systemName: icon).font(.system(size: 17, weight: .medium))
                Text(title).font(.system(size: 10, weight: .medium))
            }
            .foregroundStyle(tab == index ? mint : muted.opacity(0.8))
            .frame(maxWidth: .infinity).padding(.vertical, 5)
            .background(tab == index ? mint.opacity(0.07) : .clear)
        }
        .buttonStyle(.plain)
    }
}

struct ConnectView: View {
    @Binding var connected: Bool
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                ZStack(alignment: .bottom) {
                    RoadArtwork().frame(height: 176).clipShape(RoundedRectangle(cornerRadius: 16))
                    VStack(spacing: 8) {
                        Text(connected ? "Connected" : "Waiting for the car")
                            .font(.system(size: 21, weight: .semibold))
                        Text(connected ? "CarbitLink connection detected" : "Open CarbitLink in your car, then plug your iPhone into the USB data port.")
                            .font(.system(size: 12)).foregroundStyle(muted).multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                        Button { connected.toggle() } label: {
                            Text(connected ? "Disconnect" : "Connect car")
                                .font(.system(size: 14, weight: .semibold)).foregroundStyle(bg)
                                .frame(maxWidth: .infinity).padding(.vertical, 12)
                                .background(mint, in: RoundedRectangle(cornerRadius: 10))
                        }
                        .padding(.horizontal, 16).padding(.top, 3)
                    }
                    .padding(.bottom, 13)
                }
                VStack(alignment: .leading, spacing: 10) {
                    sectionLabel("Tools")
                    ToolRow(icon: "hand.tap", title: "Tap test", subtitle: "Walk the screen, see if the touch is responding.")
                    ToolRow(icon: "cable.connector", title: "Check USB", subtitle: "See what your phone detects.")
                    ToolRow(icon: "iphone", title: "Preview on the phone", subtitle: "Try Android Auto for 5 minutes.")
                    ToolRow(icon: "display", title: "Simulate car", subtitle: "Run a 3-minute video test.")
                }
            }.padding(.horizontal, 16).padding(.top, 8).padding(.bottom, 18)
        }
    }
}

struct SessionsView: View {
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 13) {
                Text("Sessions").font(.system(size: 24, weight: .semibold)).padding(.bottom, 2)
                ToolRow(icon: "exclamationmark.circle", title: "Last connection issue", subtitle: "No USB accessory found")
                ToolRow(icon: "cable.connector", title: "WiredLink check", subtitle: "Last USB connection with a reply")
                ToolRow(icon: "arrow.triangle.2.circlepath", title: "Last Direct session", subtitle: "No recent session")
                Text("Your two most recent USB connections").font(.system(size: 11)).foregroundStyle(muted).padding(.top, 3)
                HStack {
                    metric("Latest", value: "30 ms")
                    metric("Previous", value: "7 ms")
                }
                .padding(14).background(panel, in: RoundedRectangle(cornerRadius: 13))
                VStack(spacing: 0) {
                    dataRow("USB drive", latest: "—", previous: "—")
                    dataRow("Video", latest: "Direct", previous: "Direct")
                    dataRow("Version", latest: "0.5.27", previous: "0.5.27")
                    dataRow("Resolution", latest: "1280 × 480", previous: "1280 × 480")
                    dataRow("Frame limit", latest: "30 fps", previous: "30 fps")
                    dataRow("Last output", latest: "9.9 fps", previous: "10.0 fps")
                }
                .padding(12).background(panel, in: RoundedRectangle(cornerRadius: 13))
                ToolRow(icon: "chart.bar", title: "Show details", subtitle: "View session diagnostics and measurements.")
            }.padding(16)
        }
    }
    private func metric(_ title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title).font(.system(size: 10)).foregroundStyle(muted)
            Text(value).font(.system(size: 22, weight: .medium, design: .rounded)).foregroundStyle(mint)
        }.frame(maxWidth: .infinity, alignment: .leading)
    }
    private func dataRow(_ name: String, latest: String, previous: String) -> some View {
        HStack {
            Text(name).foregroundStyle(muted)
            Spacer()
            Text(latest).foregroundStyle(mint).frame(width: 90, alignment: .center)
            Text(previous).foregroundStyle(.white.opacity(0.75)).frame(width: 65, alignment: .trailing)
        }.font(.system(size: 10)).padding(.vertical, 7)
    }
}

struct SettingsView: View {
    @Binding var legacyVideo: Bool
    @Binding var sizeChoice: String
    @Binding var autoConnect: Bool
    @Binding var stayBackground: Bool
    @Binding var language: String
    @Binding var showLanguage: Bool
    private let sizes = ["Auto", "More map · smaller controls", "Larger controls"]
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 13) {
                Text("Settings").font(.system(size: 24, weight: .semibold))
                sectionLabel("Video")
                VStack(alignment: .leading, spacing: 10) {
                    ToggleRow(title: "Use legacy video", subtitle: "Direct is the default. Turn this on if the picture is distorted or shifted.", value: $legacyVideo)
                    Text("Android Auto size").font(.system(size: 12, weight: .medium))
                    ForEach(sizes, id: \.self) { option in
                        SizeOption(title: option, selected: sizeChoice == option) { sizeChoice = option }
                    }
                    Text("Android Auto places the bar and music controls. Some sizes may look the same on your screen.")
                        .font(.system(size: 10)).foregroundStyle(muted)
                }.padding(12).background(panel, in: RoundedRectangle(cornerRadius: 13))
                sectionLabel("Preferences")
                VStack(spacing: 0) {
                    Button { showLanguage = true } label: {
                        PreferenceRow(icon: "slider.horizontal.3", title: "App language", value: language)
                    }
                    Divider().overlay(.white.opacity(0.06))
                    PreferenceRow(icon: "car.side", title: "App appearance", value: "Auto · Based on device")
                }.padding(.horizontal, 12).background(panel, in: RoundedRectangle(cornerRadius: 13))
                sectionLabel("Connection")
                VStack(spacing: 0) {
                    ToggleRow(title: "Auto-connect", subtitle: "Start when CarbitLink over USB is detected.", value: $autoConnect)
                    Divider().overlay(.white.opacity(0.06))
                    ToggleRow(title: "Stay in the background", subtitle: "Keep running after the projection starts.", value: $stayBackground)
                    Divider().overlay(.white.opacity(0.06))
                    PreferenceRow(icon: "gearshape", title: "Android Auto settings", value: "")
                }.padding(12).background(panel, in: RoundedRectangle(cornerRadius: 13))
                Text("Shine Lab Next · iOS prototype 0.1.0").font(.system(size: 10)).foregroundStyle(muted).frame(maxWidth: .infinity).padding(.vertical, 8)
            }.padding(16)
        }
    }
}

struct ToolRow: View {
    let icon: String; let title: String; let subtitle: String
    var body: some View {
        HStack(spacing: 11) {
            Image(systemName: icon).font(.system(size: 15)).foregroundStyle(mint).frame(width: 19)
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.system(size: 12, weight: .semibold))
                Text(subtitle).font(.system(size: 10)).foregroundStyle(muted)
            }
            Spacer(minLength: 2)
            Image(systemName: "chevron.right").font(.system(size: 9, weight: .bold)).foregroundStyle(muted)
        }.padding(12).background(panel, in: RoundedRectangle(cornerRadius: 10))
    }
}
struct ToggleRow: View {
    let title: String; let subtitle: String; @Binding var value: Bool
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.system(size: 12, weight: .medium))
                Text(subtitle).font(.system(size: 10)).foregroundStyle(muted)
            }
            Spacer(minLength: 5)
            Toggle(title, isOn: $value).labelsHidden().tint(mint).scaleEffect(0.78, anchor: .topTrailing).frame(width: 43)
        }.padding(.vertical, 7)
    }
}
struct PreferenceRow: View {
    let icon: String; let title: String; let value: String
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon).foregroundStyle(mint).font(.system(size: 14)).frame(width: 18)
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.system(size: 12, weight: .medium))
                if !value.isEmpty { Text(value).font(.system(size: 10)).foregroundStyle(muted) }
            }
            Spacer()
            Image(systemName: "chevron.right").font(.system(size: 9)).foregroundStyle(muted)
        }.padding(.vertical, 11).contentShape(Rectangle())
    }
}
struct SizeOption: View {
    let title: String; let selected: Bool; let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 9) {
                ZStack { Circle().stroke(selected ? mint : muted, lineWidth: 1).frame(width: 15, height: 15); if selected { Circle().fill(mint).frame(width: 7, height: 7) } }
                VStack(alignment: .leading, spacing: 5) {
                    Text(title).font(.system(size: 11, weight: .medium)).foregroundStyle(.white)
                    MiniMapPreview()
                }
                Spacer(minLength: 0)
            }.padding(9).background(selected ? mint.opacity(0.09) : Color.black.opacity(0.12), in: RoundedRectangle(cornerRadius: 9))
                .overlay(RoundedRectangle(cornerRadius: 9).stroke(selected ? mint.opacity(0.55) : .white.opacity(0.05), lineWidth: 1))
        }.buttonStyle(.plain)
    }
}
struct MiniMapPreview: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 5).fill(Color(red: 0.04, green: 0.16, blue: 0.19))
            Path { p in p.move(to: CGPoint(x: 0, y: 28)); p.addCurve(to: CGPoint(x: 220, y: 8), control1: CGPoint(x: 75, y: 0), control2: CGPoint(x: 135, y: 38)) }.stroke(mint.opacity(0.8), lineWidth: 2)
            HStack { Image(systemName: "location.fill"); Spacer(); Image(systemName: "plus.magnifyingglass") }.font(.system(size: 9)).foregroundStyle(.white.opacity(0.8)).padding(7)
        }.frame(height: 43)
    }
}
struct RoadArtwork: View {
    var body: some View {
        GeometryReader { geo in
            ZStack {
                LinearGradient(colors: [Color(red: 0.02, green: 0.14, blue: 0.16), bg], startPoint: .top, endPoint: .bottom)
                Circle().fill(mint.opacity(0.45)).frame(width: 70).blur(radius: 22).offset(y: -48)
                Path { p in
                    p.move(to: CGPoint(x: geo.size.width * 0.34, y: 0)); p.addLine(to: CGPoint(x: 0, y: geo.size.height)); p.move(to: CGPoint(x: geo.size.width * 0.66, y: 0)); p.addLine(to: CGPoint(x: geo.size.width, y: geo.size.height))
                }.stroke(mint.opacity(0.25), lineWidth: 1)
                Image(systemName: "car.rear.fill").font(.system(size: 62)).foregroundStyle(Color(red: 0.12, green: 0.23, blue: 0.25)).shadow(color: mint.opacity(0.3), radius: 14).offset(y: -38)
                LinearGradient(colors: [.clear, bg.opacity(0.96)], startPoint: .center, endPoint: .bottom)
            }
        }
    }
}
struct LanguageSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selection: String
    private let options = ["Phone language", "English", "Français", "العربية"]
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("App language").font(.system(size: 18, weight: .semibold))
            ForEach(options, id: \.self) { item in
                Button { selection = item == "Phone language" ? "Auto" : item; dismiss() } label: {
                    HStack { Image(systemName: selection == item ? "largecircle.fill.circle" : "circle").foregroundStyle(mint); Text(item).foregroundStyle(.white); Spacer() }
                }
            }
            Spacer()
        }.padding(24).frame(maxWidth: .infinity, alignment: .leading).background(panel)
    }
}
struct HelpSheet: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("About Shine Lab iOS").font(.system(size: 19, weight: .semibold))
            Text("This is an interface prototype inspired by the Android reference video. USB detection, CarbitLink communication and projection controls are not implemented yet.")
                .font(.system(size: 13)).foregroundStyle(muted)
            Text("Prototype 0.1.0").font(.system(size: 11)).foregroundStyle(mint)
            Spacer()
        }.padding(24).frame(maxWidth: .infinity, alignment: .leading).background(bg)
    }
}
