base = nil
key = false
rows = ["index,note,duration"]
File.foreach(ARGV.fetch(0), encoding: "UTF-8").with_index(1) do |raw, line|
  s = raw.sub(/%.*/, "").strip
  next if s.empty? || s.match?(/\A[XT]:/)
  case s
  when /\AL:\s*([1-9]\d*)\/([1-9]\d*)\z/
    base = Rational($1.to_i,$2.to_i)
  when /\AK:\s*C\z/
    key = true
  else
    abort "line #{line}: expected L and K:C" unless key && base
    until s.empty?
      next if s.sub!(/\A[\s|]+/, "")
      m = /\A([A-G])([1-9]\d*)?(?:\/([1-9]\d*))?/.match(s)
      abort "line #{line}: unsupported #{s.inspect}" unless m
      duration = base * Rational((m[2] || "1").to_i,(m[3] || "1").to_i)
      rows << "#{rows.size},#{m[1]},#{duration}"
      s = m.post_match
    end
  end
end
abort "missing L or K:C" unless key && base
File.write("notes.csv",rows.join("\n")+"\n")
puts "notes=#{rows.size-1}"
