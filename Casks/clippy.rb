cask "clippy" do
  version "0.1.1"
  sha256 "7a4cefa1f8a5d86b9e4bcde6a4a991a4aa0937c926d8525970afda9c6a226b71"

  url "https://github.com/DuroCodes/clippy/archive/refs/tags/v#{version}.tar.gz"
  name "Clippy"
  desc "Tiny video crop and trim tool"
  homepage "https://github.com/DuroCodes/clippy"

  depends_on formula: ["ffmpeg", "rust"]
  depends_on macos: :ventura

  app "Clippy.app"
  binary "#{appdir}/Clippy.app/Contents/MacOS/clippy"

  preflight_steps do
    run "{{HOMEBREW_PREFIX}}/bin/cargo",
        args:           ["build", "--release", "--locked"],
        chdir:          "clippy-#{version}",
        env:            {
          "CARGO_HOME" => "{{staged_path}}/.cargo",
          "PATH"       => "{{HOMEBREW_PREFIX}}/bin:/usr/bin:/bin:/usr/sbin:/sbin",
        },
        network_access: true

    mkdir_p "Clippy.app/Contents/MacOS"
    mkdir_p "Clippy.app/Contents/Resources"
    copy "clippy-#{version}/target/release/clippy", "Clippy.app/Contents/MacOS/clippy"
    copy "clippy-#{version}/assets/AppIcon.icns", "Clippy.app/Contents/Resources/AppIcon.icns"
    copy "clippy-#{version}/assets/Assets.car", "Clippy.app/Contents/Resources/Assets.car"

    write_file "Clippy.app/Contents/Info.plist", <<~XML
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
        <string>AppIcon</string>
        <key>CFBundleIconName</key>
        <string>AppIcon</string>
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

    run "/usr/bin/codesign",
        args:  ["--force", "--deep", "--sign", "-", "Clippy.app"],
        chdir: "."

    remove ["clippy-#{version}", ".cargo"], recursive: true
  end
end
