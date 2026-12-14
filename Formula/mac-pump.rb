class MacPump < Formula
  desc "Keeps a developer Mac from filling up"
  homepage "https://github.com/costajoao/mac-pump"
  url "https://github.com/costajoao/mac-pump/archive/refs/tags/v0.8.2.tar.gz"
  sha256 "2e9d05e995950e3c00ef29a352f8c53236326dd5cda54dcb39299a71711266f5"
  license "MIT"
  head "https://github.com/costajoao/mac-pump.git", branch: "main"

  depends_on "go" => :build
  depends_on :macos

  def install
    system "go", "build", *std_go_args(ldflags: "-s -w")
    # Optional menu bar app, turned on with `mac-pump app install`.
    system "app/build.sh", prefix
  end

  service do
    # Wakes hourly; the command exits unless a run is due.
    run [opt_bin/"mac-pump", "clean", "--scheduled"]
    run_type :interval
    interval 3600
    log_path var/"log/mac-pump.log"
    error_log_path var/"log/mac-pump.log"
    environment_variables PATH: std_service_path_env
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/mac-pump version").strip
    assert_match "low_disk_gb", shell_output("#{bin}/mac-pump config")
  end
end
