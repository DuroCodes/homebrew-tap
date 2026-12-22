cask "clippy" do
  version "0.1.0"
  sha256 "40ff31688a0ec2bf93b6ec526711474d44081e394b7c1095f9e7299d9c04bd48"

  url "https://github.com/DuroCodes/clippy/archive/refs/tags/v#{version}.tar.gz"
  name "Clippy"
  desc "Tiny video crop and trim tool"
  homepage "https://github.com/DuroCodes/clippy"

  depends_on formula: ["ffmpeg", "rust"]
  depends_on macos: :ventura

  app "Clippy.app"
  binary "#{appdir}/Clippy.app/Contents/MacOS/clippy"

  preflight do
    src = staged_path/"clippy-#{version}"

    system_command "#{HOMEBREW_PREFIX}/bin/cargo",
                   args:  ["build", "--release", "--locked"],
                   chdir: src,
                   env:   { "PATH" => "#{HOMEBREW_PREFIX}/bin:#{ENV.fetch("PATH")}" }

    app_bundle = staged_path/"Clippy.app"
    contents = app_bundle/"Contents"
    macos = contents/"MacOS"
    resources = contents/"Resources"

    macos.mkpath
    resources.mkpath
    FileUtils.cp src/"target/release/clippy", macos/"clippy"

    actool = system_command "/usr/bin/xcrun",
                            args:         [
                              "actool", src/"assets/AppIcon.icon",
                              "--compile", resources,
                              "--output-format", "human-readable-text",
                              "--output-partial-info-plist", src/"AppIcon.plist",
                              "--app-icon", "AppIcon",
                              "--include-all-app-icons",
                              "--enable-on-demand-resources", "NO",
                              "--development-region", "en",
                              "--target-device", "mac",
                              "--minimum-deployment-target", "26.0",
                              "--platform", "macosx"
                            ],
                            must_succeed: false,
                            print_stderr: false

    icon_compiled = actool.success? && (resources/"AppIcon.icns").exist?
    unless icon_compiled
      iconset = src/"AppIcon.iconset"
      iconset.mkpath

      [
        [16, "icon_16x16.png"],
        [32, "icon_16x16@2x.png"],
        [32, "icon_32x32.png"],
        [64, "icon_32x32@2x.png"],
        [128, "icon_128x128.png"],
      ].each do |size, name|
        system_command "/usr/bin/sips",
                       args:         ["-z", size.to_s, size.to_s, src/"assets/icon.png", "--out", iconset/name],
                       print_stderr: false
      end

      FileUtils.cp src/"assets/icon.png", iconset/"icon_128x128@2x.png"
      FileUtils.cp src/"assets/icon.png", iconset/"icon_256x256.png"

      system_command "/usr/bin/iconutil",
                     args: ["-c", "icns", iconset, "-o", resources/"AppIcon.icns"]
    end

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

    system_command "/usr/bin/codesign",
                   args: ["--force", "--deep", "--sign", "-", app_bundle]

    FileUtils.rm_r src
  end
end
