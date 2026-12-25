require 'dotenv/load'
require 'discordrb'
require 'webrick'
require 'json'

bot = Discordrb::Bot.new(
	token: ENV.fetch('DISCORD_BOT_TOKEN'),
	intents: [:server_messages]
)
bot_thread = Thread.new { bot.run }
# HTTP server for the ESP32-C3 to hit.
server = WEBrick::HTTPServer.new(
	Port: ENV.fetch('ESP32_PORT'),
	BindAddress: '0.0.0.0'
)
channel_id = ENV.fetch('DISCORD_CHANNEL_ID').to_i
bot.send_message(channel_id, "iniciando...")
server.mount_proc '/notify' do |req, res|
	if not req.request_method == 'POST'
		res.status = 405
	else
		data = JSON.parse(req.body)
		message = data['message'].to_s
		bot.send_message(channel_id, message)
		res.status = 200
		res.body = 'ok'
	end
rescue JSON::ParserError
	res.status = 400
	res.body = 'invalid json'
end
trap('INT') { server.shutdown }
server.start
bot_thread.kill
