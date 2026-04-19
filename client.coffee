os = require 'os'
os2 = require 'os-utils'
fs = require 'fs'
log = console.log
http=require 'http'

log fs.readFileSync('motd').toString()
eval(fs.readFileSync('client.conf').toString())

#log "Total Memory: "+totalmem+" MB"
#log "Free Memory: "+freemem+" MB"
#log "Memory: "+avgmem+" %"
#log "CPU: "+os.cpus()[0].model
#log "Load: "+os.loadavg()

cpuusage=()->
    startUsage = process.cpuUsage();
    startTime = Date.now();  
    setTimeout ()->
        endUsage = process.cpuUsage(startUsage)
        durationMs = Date.now() - startTime
        cpuPercent = (endUsage.user + endUsage.system) / (durationMs * 10)
        log "CPU Usage: "+cpuPercent.toFixed(2)+"%"
    ,100
#cpuusage()

#log os

cpuusage2=()->
  result={}

  totalmem=Math.floor(os.totalmem() / 1024 / 1024)
  freemem=Math.floor(os.freemem() / 1024 / 1024)
  avgmem=((1-(os.freemem()/os.totalmem()))*100).toFixed(2)
  result.totalmem=totalmem
  result.freemem=freemem
  result.avgmem=avgmem

  cpus = os.cpus()
  #log "CPU Cores: "+cpus.length
  result.cores=cpus.length

  calculateCpuUsage=(cpus)->
    return cpus.map (cpu,index)->
      total = Object.values(cpu.times).reduce((acc,tv)->
        acc+tv
      ,0)
      idle = cpu.times.idle
      usage=((total - idle) / total) * 100
      return
        model: cpu.model,
        usage: usage,
        total: total,
        idle: idle,
        stat: "Core "+index+": "+usage.toFixed(2)+"% used"

  getAverage=(numbers)->
    average = numbers.reduce((sum,current)->
      sum+current.usage
    ,0)/numbers.length 
  
  cpuUsage = calculateCpuUsage(cpus)
  result.cpus=cpuUsage
  #log "CPU Usage:"
  cpuUsage.forEach (cpu,index)=>
    #log cpu.stat
  result.total=getAverage(cpuUsage)
  #log "total: "+result.total.toFixed(2)+"% used"
  return result
cpustat=cpuusage2()
#log "Model: "+cpustat.cpus[0].model
#log "CPU Usage: "+cpustat.total.toFixed(2)+"% used"
#log "Memory: "+cpustat.avgmem+" %"
getStat2=(cb)->
  result={}
  result.memory=((1-os2.freememPercentage())*100).toFixed(2)
  #log 'Memory Usage (%): '+result.memory
  result.load=os2.loadavg(1)
  #log 'Load Average (1min): '+result.load
  os2.cpuUsage (v)->
    result.cpu=(v*100).toFixed(2)
    #log 'CPU Usage (%): '+result.cpu
    cb null,result

startServer=(port)->
  server = http.createServer (req, res)->
    getStat2 (e,r)->
      res.statusCode = 200
      res.setHeader 'Content-Type','text/plain'
      res.end JSON.stringify(r,null,2)

  server.listen port,'0.0.0.0',()->
    log "Client agent ("+client_name+") running at http://127.0.0.1:"+port+"/"
    log "Add this ip ("+client_ip+") to your server config and watch out for stats"

startServer(client_port)