cask "cliq" do
  version "0.1.1"
  sha256 "0d6a33b1fbe0047599106d4b626683704d221bc87dd8387d6cb922f1a9ef0197"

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
    copy "cliq-#{version}/assets/AppIcon.icns", "Cliq.app/Contents/Resources/AppIcon.icns"
    copy "cliq-#{version}/assets/Assets.car", "Cliq.app/Contents/Resources/Assets.car"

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
        <key>CFBundleIconName</key>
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

    run "/usr/bin/codesign",
        args:  ["--force", "--deep", "--sign", "-", "Cliq.app"],
        chdir: "."

    remove ["cliq-#{version}", ".cargo"], recursive: true
  end

  postflight_steps do
    run "/usr/bin/tccutil",
        args:         ["reset", "Accessibility", "com.durocodes.cliq"],
        must_succeed: false
  end
end
