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

  preflight_steps do
    run "{{HOMEBREW_PREFIX}}/bin/cargo",
        args:           ["build", "--release", "--locked"],
        chdir:          "cliq-#{version}",
        env:            {
          "CARGO_HOME" => "{{staged_path}}/.cargo",
          "PATH"       => "{{HOMEBREW_PREFIX}}/bin:/usr/bin:/bin:/usr/sbin:/sbin",
        },
        network_access: true

    mkdir_p "Cliq.app/Contents/MacOS"
    mkdir_p "Cliq.app/Contents/Resources"
    copy "cliq-#{version}/target/release/cliq", "Cliq.app/Contents/MacOS/cliq"

    run "/usr/bin/xcrun",
        args:         [
          "actool", "cliq-#{version}/assets/AppIcon.icon",
          "--compile", "Cliq.app/Contents/Resources",
          "--output-format", "human-readable-text",
          "--output-partial-info-plist", "cliq-#{version}/AppIcon.plist",
          "--app-icon", "AppIcon",
          "--include-all-app-icons",
          "--enable-on-demand-resources", "NO",
          "--development-region", "en",
          "--target-device", "mac",
          "--minimum-deployment-target", "26.0",
          "--platform", "macosx"
        ],
        chdir:        ".",
        must_succeed: false,
        print_stderr: false

    unless_path_exists "Cliq.app/Contents/Resources/AppIcon.icns" do
      mkdir_p "cliq-#{version}/AppIcon.iconset"

      run "/usr/bin/sips",
          args:         ["-z", "16", "16", "cliq-#{version}/assets/icon.png", "--out",
                         "cliq-#{version}/AppIcon.iconset/icon_16x16.png"],
          chdir:        ".",
          print_stderr: false
      run "/usr/bin/sips",
          args:         ["-z", "32", "32", "cliq-#{version}/assets/icon.png", "--out",
                         "cliq-#{version}/AppIcon.iconset/icon_16x16@2x.png"],
          chdir:        ".",
          print_stderr: false
      run "/usr/bin/sips",
          args:         ["-z", "32", "32", "cliq-#{version}/assets/icon.png", "--out",
                         "cliq-#{version}/AppIcon.iconset/icon_32x32.png"],
          chdir:        ".",
          print_stderr: false
      run "/usr/bin/sips",
          args:         ["-z", "64", "64", "cliq-#{version}/assets/icon.png", "--out",
                         "cliq-#{version}/AppIcon.iconset/icon_32x32@2x.png"],
          chdir:        ".",
          print_stderr: false
      run "/usr/bin/sips",
          args:         ["-z", "128", "128", "cliq-#{version}/assets/icon.png", "--out",
                         "cliq-#{version}/AppIcon.iconset/icon_128x128.png"],
          chdir:        ".",
          print_stderr: false

      copy "cliq-#{version}/assets/icon.png", "cliq-#{version}/AppIcon.iconset/icon_128x128@2x.png"
      copy "cliq-#{version}/assets/icon.png", "cliq-#{version}/AppIcon.iconset/icon_256x256.png"

      run "/usr/bin/iconutil",
          args:  ["-c", "icns", "cliq-#{version}/AppIcon.iconset", "-o", "Cliq.app/Contents/Resources/AppIcon.icns"],
          chdir: "."
    end

    write_file "Cliq.app/Contents/Info.plist", <<~XML
      <?xml version="1.0" encoding="UTF-8"?>
      <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
      <plist version="1.0">
      <dict>
        <key>CFBundleDisplayName</key>
        <string>Cliq</string>
        <key>CFBundleExecutable</key>
        <string>cliq</string>
        <key>CFBundleIconFile</key>
        <string>AppIcon</string>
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

    if_path_exists "Cliq.app/Contents/Resources/Assets.car" do
      inreplace "Cliq.app/Contents/Info.plist",
                "  <key>CFBundleIconFile</key>\n  <string>AppIcon</string>",
                "  <key>CFBundleIconFile</key>\n  <string>AppIcon</string>\n  " \
                "<key>CFBundleIconName</key>\n  <string>AppIcon</string>"
    end

    run "/usr/bin/codesign",
        args:  ["--force", "--deep", "--sign", "-", "Cliq.app"],
        chdir: "."

    remove ["cliq-#{version}", ".cargo"], recursive: true
  end
end
