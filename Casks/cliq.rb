cask "cliq" do
  version "0.1.0"
  sha256 "3a9cb6d8508ece401a972ea38c23aad85050dad20ad68099c674574cfe2716cb"

  url "https://github.com/DuroCodes/cliq/archive/refs/tags/v#{version}.tar.gz"
  name "Cliq"
  desc "Tiny cross-platform autoclicker"
  homepage "https://github.com/DuroCodes/cliq"

  depends_on formula: "rust"
  depends_on macos: :ventura

  app "Cliq.app"
  binary "#{appdir}/Cliq.app/Contents/MacOS/cliq"

  preflight do
    src = staged_path/"cliq-#{version}"

    system_command "#{HOMEBREW_PREFIX}/bin/cargo",
                   args:  ["build", "--release", "--locked"],
                   chdir: src,
                   env:   { "PATH" => "#{HOMEBREW_PREFIX}/bin:#{ENV.fetch("PATH")}" }

    app_bundle = staged_path/"Cliq.app"
    contents = app_bundle/"Contents"
    macos = contents/"MacOS"
    resources = contents/"Resources"

    macos.mkpath
    resources.mkpath
    FileUtils.cp src/"target/release/cliq", macos/"cliq"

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

    system_command "/usr/bin/codesign",
                   args: ["--force", "--deep", "--sign", "-", app_bundle]

    FileUtils.rm_r src
  end
end
