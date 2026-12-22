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

    run "/usr/bin/xcrun",
        args:         [
          "actool", "clippy-#{version}/assets/AppIcon.icon",
          "--compile", "Clippy.app/Contents/Resources",
          "--output-format", "human-readable-text",
          "--output-partial-info-plist", "clippy-#{version}/AppIcon.plist",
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

    unless_path_exists "Clippy.app/Contents/Resources/AppIcon.icns" do
      mkdir_p "clippy-#{version}/AppIcon.iconset"

      run "/usr/bin/sips",
          args:         ["-z", "16", "16", "clippy-#{version}/assets/icon.png", "--out",
                         "clippy-#{version}/AppIcon.iconset/icon_16x16.png"],
          chdir:        ".",
          print_stderr: false
      run "/usr/bin/sips",
          args:         ["-z", "32", "32", "clippy-#{version}/assets/icon.png", "--out",
                         "clippy-#{version}/AppIcon.iconset/icon_16x16@2x.png"],
          chdir:        ".",
          print_stderr: false
      run "/usr/bin/sips",
          args:         ["-z", "32", "32", "clippy-#{version}/assets/icon.png", "--out",
                         "clippy-#{version}/AppIcon.iconset/icon_32x32.png"],
          chdir:        ".",
          print_stderr: false
      run "/usr/bin/sips",
          args:         ["-z", "64", "64", "clippy-#{version}/assets/icon.png", "--out",
                         "clippy-#{version}/AppIcon.iconset/icon_32x32@2x.png"],
          chdir:        ".",
          print_stderr: false
      run "/usr/bin/sips",
          args:         ["-z", "128", "128", "clippy-#{version}/assets/icon.png", "--out",
                         "clippy-#{version}/AppIcon.iconset/icon_128x128.png"],
          chdir:        ".",
          print_stderr: false

      copy "clippy-#{version}/assets/icon.png", "clippy-#{version}/AppIcon.iconset/icon_128x128@2x.png"
      copy "clippy-#{version}/assets/icon.png", "clippy-#{version}/AppIcon.iconset/icon_256x256.png"

      run "/usr/bin/iconutil",
          args:  ["-c", "icns", "clippy-#{version}/AppIcon.iconset", "-o", "Clippy.app/Contents/Resources/AppIcon.icns"],
          chdir: "."
    end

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

    if_path_exists "Clippy.app/Contents/Resources/Assets.car" do
      inreplace "Clippy.app/Contents/Info.plist",
                "  <key>CFBundleIconFile</key>\n  <string>AppIcon</string>",
                "  <key>CFBundleIconFile</key>\n  <string>AppIcon</string>\n  " \
                "<key>CFBundleIconName</key>\n  <string>AppIcon</string>"
    end

    run "/usr/bin/codesign",
        args:  ["--force", "--deep", "--sign", "-", "Clippy.app"],
        chdir: "."

    remove ["clippy-#{version}", ".cargo"], recursive: true
  end
end
