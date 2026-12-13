class MacPump < Formula
  desc "Keeps a developer Mac from filling up"
  homepage "https://github.com/costajoao/mac-pump"
  url "https://github.com/costajoao/mac-pump/archive/refs/tags/v0.6.0.tar.gz"
  sha256 "944bea17e5810bd83d5b1e7ad1c02efbe44a76e4307740f6b2b3ce719cf1a6cf"
  license "MIT"
  head "https://github.com/costajoao/mac-pump.git", branch: "main"

  depends_on "go" => :build
  depends_on :macos

  def install
    system "go", "build", *std_go_args(ldflags: "-s -w")
    # Optional menu bar item, turned on with `mac-pump bar install`.
    system "swiftc", "-O", "bar/mac-pump-bar.swift", "-o", bin/"mac-pump-bar"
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
