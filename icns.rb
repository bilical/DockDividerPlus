# ICNS chunk types in ascending point size, first 1x then 2x.
tags = %w[icp4 ic11 icp5 ic12 ic07 ic13 ic08 ic14 ic09 ic10]
sizes = [16, 32, 128, 256, 512].product(["", "@2x"])
ARGV.each do |name|
  chunks = tags.zip(sizes).map do |tag, (n, suffix)|
    data = File.binread("#{name}.iconset/icon_#{n}x#{n}#{suffix}.png")
    tag + [data.size + 8].pack("N") + data
  end.join
  File.binwrite("#{name}.icns", "icns" + [chunks.size + 8].pack("N") + chunks)
end
