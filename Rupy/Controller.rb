require 'net/http'
require 'uri'
require 'json'
# ----------------------

SERVER    = "http://127.0.0.1:8080"   # must match Python server port
AUTH_HEADER_NAME  = "X-Required-Header"
AUTH_HEADER_VALUE = "rupy"           
# ----------------------

def c2_headers
  {
    "Content-Type"      => "application/json",
    "User-Agent"        => "Mozilla/5.0 (Windows NT 10.0; Win64; x64) " \
                           "AppleWebKit/537.36 (KHTML, like Gecko) " \
                           "Chrome/146.0.0.0 Safari/537.36",
    AUTH_HEADER_NAME    => AUTH_HEADER_VALUE,
  }
end

def send_json(path, payload_hash)
  uri  = URI.join(SERVER, path)
  http = Net::HTTP.new(uri.host, uri.port)
  http.use_ssl      = (uri.scheme == "https")
  http.open_timeout = 5
  http.read_timeout = 15

  req = Net::HTTP::Post.new(uri.request_uri, c2_headers)
  req.body = JSON.generate(payload_hash)

  http.request(req)
rescue => e
  puts "[!] request failed: #{e.class}: #{e.message}"
  nil
end

def send_command
  print('Enter PowerShell command (e.g. whoami): ')
  cmd = gets&.chomp
  if cmd.nil? || cmd.empty?
    puts "[!] nothing entered"
    return
  end

  payload = { "cmd" => cmd }
  puts "\n[>] sending to #{SERVER} ..."
  resp = send_json("/", payload)

  if resp.nil?
    puts "[!] no response"
    return
  end

  puts "[+] #{resp.code} #{resp.message}"
  begin
    parsed = JSON.parse(resp.body)
    puts "stdout:     #{parsed['stdout']}"
    puts "stderr:     #{parsed['stderr']}"
    puts "returncode: #{parsed['returncode']}"
  rescue JSON::ParserError
    puts resp.body
  end
end

def send_raw_json
  puts 'Paste JSON body (one line, e.g. {"cmd":"whoami"}):'
  raw = gets&.chomp
  if raw.nil? || raw.empty?
    puts "[!] nothing entered"
    return
  end
  begin
    payload = JSON.parse(raw)
  rescue JSON::ParserError => e
    puts "[!] not valid JSON: #{e.message}"
    return
  end
  resp = send_json("/", payload)
  if resp.nil?
    puts "[!] no response"
    return
  end
  puts "[+] #{resp.code} #{resp.message}"
  puts resp.body
end

def main
  loop do
    puts "\nRupy Bridge Controller"
    puts " "
    puts "-" * 20
    puts "[1] Send command (whoami-style)"
    puts "[2] Send raw JSON"
    puts "[3] Help"
    puts "[4] Exit"
    print "Select One: "
    case gets&.chomp
    when "1" then send_command
    when "2" then send_raw_json
    when "3"
      puts "\nServer:  #{SERVER}"
      puts "Header:  #{AUTH_HEADER_NAME}: #{AUTH_HEADER_VALUE}"
      puts 'Body:    {"cmd": "<powershell command>"}'
    when "4" then break
    else puts "[!] invalid choice"
    end
  end
end

main if __FILE__ == $PROGRAM_NAME