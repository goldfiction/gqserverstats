fs=require "fs"
async=require "async"
request = require 'request'
chalk=require 'chalk'
#log=console.log
eval(fs.readFileSync("server.conf").toString())
console.log fs.readFileSync('motd').toString()

output=""
log=(str)->
  output+=str+"\n"
  return output

run=(servers)->
  output=""
  console.log chalk.yellow "pinging servers..."
  async.eachOf servers,(value, key, callback)->
    request "http://"+value+"/",(error, response, body)->
      log chalk.yellow key+" ["+value+"]"
      if !error&&response.statusCode == 200
        log chalk.green "Status: Online -> "+JSON.stringify(JSON.parse(body))
        callback()
      else
        log chalk.red "Status: Offline -> X"
        callback()
  ,(err,r)->
    if err
      console.error(err.message)
    else
      log 'All items processed @ '+(new Date().toLocaleString())
      log '----'
      console.log(output)

run(servers)
setInterval ()->
  run(servers)
,10000

