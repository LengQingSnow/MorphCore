set round $::env(DRT_ROUND)
read_db /rounds/drt_iter${round}.odb
write_def /tmp/round-${round}.def
puts "ROUND_EXPORTED $round"
