# typed: strict
# frozen_string_literal: true

class Orphos < Formula
  desc "Gene prediction tool for finding protein-coding genes in microbial genomes"
  homepage "https://github.com/FullHuman/orphos"
  license "GPL-3.0-or-later"

  on_macos do
    on_arm do
      url "https://github.com/FullHuman/orphos/releases/download/v0.6.0/orphos-cli-aarch64-darwin.tar.gz"
      sha256 "7238097012e68589039d89f10f1d46ffe17b1c6e021c5a6f27c010308cb9625b"
    end

    # The releases have no binary for Intel Macs, so Orphos is built from
    # the sources of the release there.
    on_intel do
      url "https://github.com/FullHuman/orphos/archive/refs/tags/v0.6.0.tar.gz"
      sha256 "cc661f8c42dc8844b3f4ed49023e53324b7a4036c6968ee36f9cf037d8d9a21a"

      depends_on "rust" => :build
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/FullHuman/orphos/releases/download/v0.6.0/orphos-cli-aarch64-linux.tar.gz"
      sha256 "5456fe6977b37973623aaad064260f78fb8dcd261c175f702da2d8d93f70094d"
    end

    on_intel do
      url "https://github.com/FullHuman/orphos/releases/download/v0.6.0/orphos-cli-x86_64-linux.tar.gz"
      sha256 "26e9195d3ce90cfb22ab4d605d1715b580d3e129ad55d34c46e19803e2b31ebc"
    end
  end

  def install
    if OS.mac? && Hardware::CPU.intel?
      system "cargo", "install", *std_cargo_args(path: "orphos-cli")
    else
      # A release archive holds one file, the binary, named after its platform.
      bin.install Dir["orphos-cli-*"].first => "orphos"
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/orphos --version")

    gene = "ATGAAACGCATTAGCACCACCATTACCACCACCATCACCATTACCACAGGTAACGGTGCGGGCTGA"
    (testpath/"contigs.fasta").write <<~FASTA
      >first
      #{gene * 6}
      >second
      #{gene * 8}
    FASTA
    output = shell_output("#{bin}/orphos -q -p meta -f gff -i contigs.fasta")
    assert_match "# Sequence Data: seqnum=2;", output
    assert_match "\tCDS\t", output
  end
end
