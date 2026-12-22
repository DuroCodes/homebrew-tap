class Clippy < Formula
  desc "Tiny video crop and trim tool"
  homepage "https://github.com/DuroCodes/clippy"
  url "https://github.com/DuroCodes/clippy/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "40ff31688a0ec2bf93b6ec526711474d44081e394b7c1095f9e7299d9c04bd48"
  license "MIT"
  head "https://github.com/DuroCodes/clippy.git", branch: "main"

  depends_on "rust" => :build
  depends_on "ffmpeg"
  depends_on :macos

  def install
    system "cargo", "install", *std_cargo_args

    app = prefix/"Clippy.app"
    contents = app/"Contents"
    macos = contents/"MacOS"
    resources = contents/"Resources"

    macos.mkpath
    resources.mkpath
    cp bin/"clippy", macos/"clippy"

    build_icon(resources)

    icon_name = if (resources/"Assets.car").exist?
      "\n  <key>CFBundleIconName</key>\n  <string>AppIcon</string>"
    else
      ""
    end

    (contents/"Info.plist").write <<~XML
      <?xml version="1.0" encoding="UTF-8"?>
      <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
      <plist version="1.0">
      <dict>
        <key>CFBundleDisplayName</key>
        <string>Clippy</string>
        <key>CFBundleDocumentTypes</key>
        <array>
          <dict>
            <key>CFBundleTypeName</key>
            <string>Video</string>
            <key>CFBundleTypeRole</key>
            <string>Viewer</string>
            <key>LSItemContentTypes</key>
            <array>
              <string>public.movie</string>
              <string>public.mpeg-4</string>
              <string>com.apple.quicktime-movie</string>
            </array>
          </dict>
        </array>
        <key>CFBundleExecutable</key>
        <string>clippy</string>
        <key>CFBundleIconFile</key>
        <string>AppIcon</string>#{icon_name}
        <key>CFBundleIdentifier</key>
        <string>com.durocodes.clippy</string>
        <key>CFBundleName</key>
        <string>Clippy</string>
        <key>CFBundlePackageType</key>
        <string>APPL</string>
        <key>CFBundleShortVersionString</key>
        <string>#{version}</string>
        <key>CFBundleVersion</key>
        <string>#{version}</string>
        <key>LSMinimumSystemVersion</key>
        <string>13.0</string>
        <key>NSHighResolutionCapable</key>
        <true/>
      </dict>
      </plist>
    XML

    system "codesign", "--force", "--deep", "--sign", "-", app
  end

  def caveats
    <<~EOS
      To add Clippy.app to /Applications:
        ln -sf #{opt_prefix}/Clippy.app /Applications/Clippy.app
    EOS
  end

  test do
    assert_path_exists bin/"clippy"
    assert_path_exists prefix/"Clippy.app/Contents/MacOS/clippy"
  end

  private

  def build_icon(resources)
    compiled = quiet_system(
      "xcrun", "actool", "assets/AppIcon.icon",
      "--compile", resources,
      "--output-format", "human-readable-text",
      "--output-partial-info-plist", buildpath/"AppIcon.plist",
      "--app-icon", "AppIcon",
      "--include-all-app-icons",
      "--enable-on-demand-resources", "NO",
      "--development-region", "en",
      "--target-device", "mac",
      "--minimum-deployment-target", "26.0",
      "--platform", "macosx"
    )
    return if compiled && (resources/"AppIcon.icns").exist?

    iconset = buildpath/"AppIcon.iconset"
    iconset.mkpath

    [
      [16, "icon_16x16.png"],
      [32, "icon_16x16@2x.png"],
      [32, "icon_32x32.png"],
      [64, "icon_32x32@2x.png"],
      [128, "icon_128x128.png"],
    ].each do |size, name|
      system "sips", "-z", size.to_s, size.to_s, "assets/icon.png", "--out", iconset/name
    end

    cp "assets/icon.png", iconset/"icon_128x128@2x.png"
    cp "assets/icon.png", iconset/"icon_256x256.png"

    system "iconutil", "-c", "icns", iconset, "-o", resources/"AppIcon.icns"
  end
end
