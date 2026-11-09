# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Rscript experience.R NEW_OUTPUT_DIRECTORY [SUPPLIED_CSV]
library(PlotEngine)
library(data.table)
args<-commandArgs(TRUE);out<-args[1]
if(dir.exists(out))stop('Choose a new output directory')
file<-if(length(args)>1)args[2] else system.file('examples/supplied-system/states.csv',package='PlotEngine',mustWork=TRUE)
d<-fread(file);original<-copy(d)
invisible(vi_config(trust=FALSE))
make<-function(x)vi_evolution(function(z)vi_selection(Points(z,x,'outcome',group='id',symbol_size=16,
 TitleParams=TitleParams(text=if(x=='cost')'Supplied resource / outcome states' else 'Supplied emissions / outcome states'),
 x_label=x,y_label='Outcome index',legend='bottom',tooltip_fields=c('id','scenario','time','lower','upper')
 ),keys='id',scope='entity'),d,time='time',keys='id',scenario='scenario',playback_group='supplied-system')
a<-make('cost');b<-make('emissions')
intervals<-vi_evolution(function(z)Forest(z,'id','outcome','lower','upper',TitleParams=TitleParams(text='Supplied bounds; no confidence level')),d,time='time',keys='id',scenario='scenario',playback_group='supplied-system')
board<-vi_board(list(a,b,intervals),columns=2,link='supplied-system',link_mode='selection')
vi_export(board,out,title='Illustrative supplied system; no optimization or estimation in VI')
vi_save(board,paste0(out,'.rds'));restored<-vi_open(paste0(out,'.rds'))
stopifnot(isTRUE(all.equal(board,restored)),identical(d,original))
cat('Saved, reopened and exported supplied R system without script trust\n')
