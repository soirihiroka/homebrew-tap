cask "shrimply-nori" do
  version "20261213072416,8f4d8bfae317,0.2.1"
  sha256 "e2904af8b64698d77de6521d40615d40457020814f27f21cb52a8e536df7153c"

  build_time, revision, app_version = version.csv
  timestamp = "#{build_time[0, 8]}T#{build_time[8, 6]}Z"
  release_tag = "dev-#{timestamp}-#{app_version}-#{revision}"
  url "https://github.com/soirihiroka/shrimply/releases/download/#{release_tag}/shrimply-nori-macos-arm64.zip"
  name "Shrimply Nori"
  desc "Video editor with the Nori interface"
  homepage "https://github.com/soirihiroka/shrimply"

  livecheck do
    url :url
    regex(/\Adev-(\d{8})T(\d{6})Z-(\d+\.\d+\.\d+)-([0-9a-f]{12})\z/i)
    strategy :github_releases do |json, regex|
      json.filter_map do |release|
        next if release["draft"]
        next unless release["assets"].any? do |asset|
          asset["name"] == "shrimply-nori-macos-arm64.zip" && asset["state"] == "uploaded"
        end

        match = release["tag_name"].match(regex)
        next unless match

        "#{match[1]}#{match[2]},#{match[4]},#{match[3]}"
      end
    end
  end

  depends_on arch: :arm64
  depends_on macos: :sequoia

  app "Shrimply Nori.app"

  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/Shrimply Nori.app"]
  end
end
