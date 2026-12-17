#---------------------------------------------------------------------------------------
#   deploy.sh
#---------------------------------------------------------------------------------------
#   Params
#---------------------------------------------------------------------------------------
version="deploy.sh, Dec 17 2026 : 1.01 "
. deployparams
#---------------------------------------------------------------------------------------
#   Some parameters
#---------------------------------------------------------------------------------------
lastcommand=""
DATESIGNATURE=`date +"%Y-%m-%d"`
#---------------------------------------------------------------------------------------
#   Running under cygwin ?
#---------------------------------------------------------------------------------------
if [ ! -z $OSTYPE ]
then
    if [ $OSTYPE == "cygwin" ]
    then
        alias clear='cmd /c cls'
    fi
fi
if [ ! -f $LOCALTRACE ]
then
  touch $LOCALTRACE
  log "ADMIN: Log file $LOCALTRACE initialized for Ratoon admin"
fi
#---------------------------------------------------------------------------------------
#   Some utility routine
#---------------------------------------------------------------------------------------
# Logger
#---------------------------------------------------------------------------------------
log() 
{
        echo "`date` : $version $1" >> $LOCALTRACE
        echo "`date` : $1"
}
#---------------------------------------------------------------------------------------
#   Main menu 
#---------------------------------------------------------------------------------------
menu()
{
  clear
  echo 
  echo "[ $version ]"
  echo "[ `date` ]"
  echo 
  echo "-------------------------------------------------------------------------------"
  echo " D E P L O Y "
  echo "-------------------------------------------------------------------------------"
  echo "  0 / Deploy Full React proto in cloud"
  echo "  1 / Deploy Server React proto in cloud"
  echo "  2 / Deploy Client React proto in cloud"
  echo "-------------------------------------------------------------------------------"
  echo " L O G S"
  echo "-------------------------------------------------------------------------------"
  echo "  log                  View all actions log" 
  echo "  latestlog            View latest actions log" 
  echo
  echo
}
#---------------------------------------------------------------------------------------
#   Start requested action 
#---------------------------------------------------------------------------------------
parsecommand() {
  command=`echo $1 | tr A-Z a-z`
  case "$command" in 
    '0')        deployFull
                ;;
    '1')        deployServer
                ;;
    '2')        deployClient
                ;;
    'log')      echo
                less $LOCALTRACE
                ;;    
    'latestlog') echo
                tail -n 10 $LOCALTRACE
                ;;    
    'x')        echo;echo "Latest actions";echo
                exit 0
                ;;    
    *)          log "ERR: Unknown command"
                ;;
  esac
  echo; ANSWER=`./ask.sh "Back to menu <CR> "`
}
#---------------------------------------------------------------------------------------
#   S U B   R O U T I N E S
#---------------------------------------------------------------------------------------
deployFull() {
  tar cv -f $DATESIGNATURE-deploy.zip -C .. client/dist client/vite.config.js client/package.json \
                                          server/server.js server/services/ server/package.json \
                                          server/.env
  tar tvf $DATESIGNATURE-deploy.zip
  scp $DATESIGNATURE-deploy.zip $REMOTESHELLUSER@$REMOTEHOST:$REMOTEPROD/$DATESIGNATURE-deploy.zip
  ssh -x "$REMOTESHELLUSER@$REMOTEHOST" <<-EOF
    ls -l ~/YOURPROJECT/template/*.zip
    cd ~/YOURPROJECT/template
    tar xvf $DATESIGNATURE-deploy.zip
    exit
EOF
}
#---------------------------------------------------------------------------------------
deployServer() {
  tar cv -f $DATESIGNATURE-deploy-server.zip -C .. server/server.js server/services/ server/package.json \
                                          server/.env
  tar tvf $DATESIGNATURE-deploy-server.zip
  scp $DATESIGNATURE-deploy-server.zip $REMOTESHELLUSER@$REMOTEHOST:$REMOTEPROD/$DATESIGNATURE-deploy-server.zip
  ssh -x "$REMOTESHELLUSER@$REMOTEHOST" <<-EOF
    ls -l ~/YOURPROJECT/template/*.zip
    cd ~/YOURPROJECT/template
    tar xvf $DATESIGNATURE-deploy-server.zip
    exit
EOF
}
#---------------------------------------------------------------------------------------
deployClient() {
  tar cv -f $DATESIGNATURE-deploy-client.zip -C .. client/dist client/vite.config.js client/package.json
  tar tvf $DATESIGNATURE-deploy-client.zip
  scp $DATESIGNATURE-deploy-client.zip $REMOTESHELLUSER@$REMOTEHOST:$REMOTEPROD/$DATESIGNATURE-deploy-client.zip
  ssh -x "$REMOTESHELLUSER@$REMOTEHOST" <<-EOF
    ls -l ~/YOURPROJECT/template/*.zip
    cd ~/YOURPROJECT/template
    tar xvf $DATESIGNATURE-deploy-client.zip
    exit
EOF
}
#---------------------------------------------------------------------------------------
#   C H E C K   A L L   R E Q U I R E D   V A R I A B L E S    A R E    S E T 
#---------------------------------------------------------------------------------------
checkEnvironmentVariables()
{
  if [ -z $LOCALWEBDIR ]; then
    log "ERR: \$LOCALWEBDIR not set"
    log "INF: Set it to the location of your web project."
    log "INF: For example, \$HOME/yourporjectroot"
    exit 1
  fi
  if [ -z $LOCALTRACE ]; then
    log "ERR: \$LOCALTRACE not set"
    log "INF: Set it to the location of complete path of the admin log file."
    log "INF: For example, /tmp/O2ratoon-admin.log"
    exit 1
  fi
  if [ -z $REMOTEPROD ]; then
    log "ERR: \$REMOTEPROD not set"
    log "INF: Set it to the location of the BAB environment ON THE REMOTE SYSTEM."
    log "INF: For example, PROD/bomerle"
    exit 1
  fi
  if [ -z $LOCALBACKUPDIR ]; then
    log "ERR: \$LOCALBACKUPDIR not set"
    log "INF: Set it to the location of your backup files."
    log "INF: For example, \$HOME/bomerleprocs/backups"
    exit 1
  fi
}
#---------------------------------------------------------------------------------------
#   R E P O R T   E N V   V A R I A B L E S   S E T T I N G S
#---------------------------------------------------------------------------------------
reportEnvironmentVariables()
{
  log 'ADMIN: Current environment variables:'
  echo;echo;
  log "  \$LOCALWEBDIR = $LOCALWEBDIR"
  log "  \$LOCALBACKUPDIR = $LOCALBACKUPDIR"
  log "  \$LOCALTRACE = $LOCALTRACE"
  log "  \$REMOTEPROD = $REMOTEPROD"
  echo;echo;
  ANSWER=`./ask.sh "Return to menu <CR> "`
}
#---------------------------------------------------------------------------------------
#   S T A R T   H E R E
#---------------------------------------------------------------------------------------
clear
echo ""
echo "$version"
echo ""
checkEnvironmentVariables
# reportEnvironmentVariables
#---------------------------------------------------------------------------------------
#   M E N U    L O O P
#---------------------------------------------------------------------------------------
while [ 1 ]
do
  menu
  ANSWER=`./ask.sh "Enter a command listed above or X to exit : " "$lastcommand"`
  if [ -z $ANSWER ]
  then
    break
  else
    lastcommand=$ANSWER
    parsecommand $ANSWER
  fi
done
