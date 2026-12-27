cask "shrimply-nori" do
  version "20261213183537,3c2af05b72f4,0.2.1"
  sha256 "caab0bcc66a1039598536327cd9ff4c653a69346dd9b157215f3a7f82c428d77"

  build_time, revision, app_version = version.csv
  timestamp = "#{build_time[0, 8]}T#{build_time[8, 6]}Z"
  release_tag = "dev-#{timestamp}-#{app_version}-#{revision}"
  url "https://github.com/soirihiroka/shrimply/releases/download/#{release_tag}/shrimply-nori-macos-arm64.zip"
  name "Shrimply Nori"
  desc "Video editor with the Nori interface"
  homepage "https://github.com/soirihiroka/shrimply"

  livecheck do
    skip "Standalone Nori builds ended when Nori became the main Shrimply editor."
  end

  depends_on arch: :arm64
  depends_on macos: :sequoia

  app "Shrimply Nori.app"

  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/Shrimply Nori.app"]
  end
end
