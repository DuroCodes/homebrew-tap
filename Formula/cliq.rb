class Cliq < Formula
  desc "Tiny cross-platform autoclicker"
  homepage "https://github.com/DuroCodes/cliq"
  url "https://github.com/DuroCodes/cliq/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "3a9cb6d8508ece401a972ea38c23aad85050dad20ad68099c674574cfe2716cb"
  license "MIT"
  head "https://github.com/DuroCodes/cliq.git", branch: "main"

  depends_on "rust" => :build
  depends_on :macos

  def install
    system "cargo", "install", *std_cargo_args

    app = prefix/"Cliq.app"
    contents = app/"Contents"
    macos = contents/"MacOS"
    resources = contents/"Resources"

    macos.mkpath
    resources.mkpath
    cp bin/"cliq", macos/"cliq"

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
        <string>Cliq</string>
        <key>CFBundleExecutable</key>
        <string>cliq</string>
        <key>CFBundleIconFile</key>
        <string>AppIcon</string>#{icon_name}
        <key>CFBundleIdentifier</key>
        <string>com.durocodes.cliq</string>
        <key>CFBundleName</key>
        <string>Cliq</string>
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
      To add Cliq.app to /Applications:
        ln -sf #{opt_prefix}/Cliq.app /Applications/Cliq.app
    EOS
  end

  test do
    assert_path_exists bin/"cliq"
    assert_path_exists prefix/"Cliq.app/Contents/MacOS/cliq"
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
