cask "craic" do
  version "20261203024004,d7c0a55f7eba,0.1.0"
  sha256 "d956ecbdf07965d2c820b5dd0bf68e80805c24e7f5cb43616671ce1baa7f9463"

  build_time, revision, app_version = version.csv
  timestamp = "#{build_time[0, 8]}T#{build_time[8, 6]}Z"
  release_tag = "dev-#{timestamp}-#{app_version}-#{revision}"
  url "https://github.com/soirihiroka/craic/releases/download/#{release_tag}/craic-macos-arm64.zip"
  name "Craic"
  desc "Development environment"
  homepage "https://github.com/soirihiroka/craic"

  livecheck do
    url :url
    regex(/\Adev-(\d{8})T(\d{6})Z-(\d+\.\d+\.\d+)-([0-9a-f]{12})\z/i)
    strategy :github_releases do |json, regex|
      json.filter_map do |release|
        next if release["draft"]
        next unless release["assets"].any? do |asset|
          asset["name"] == "craic-macos-arm64.zip" && asset["state"] == "uploaded"
        end

        match = release["tag_name"].match(regex)
        next unless match

        "#{match[1]}#{match[2]},#{match[4]},#{match[3]}"
      end
    end
  end

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "Craic.app"

  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/Craic.app"]
  end
end
