"""Independent selected calculations from the exercise text, not tests of pcaLab."""
import math,csv,sys
from pathlib import Path
import numpy as np
from fractions import Fraction as F
from sklearn.metrics import adjusted_rand_score
rows=[]
def check(id,quantity,actual,expected,tol=1e-9):
 a=np.asarray(actual,dtype=float); e=np.asarray(expected,dtype=float); assert a.shape==e.shape
 err=float(np.max(np.abs(a-e))); rows.append(dict(exercise=id,quantity=quantity,computed=str(a.tolist()),source_target=str(e.tolist()),max_abs_error=err,tolerance=tol,passed=err<=tol,scope='independent selected arithmetic or algebra'))
# Targets transcribed from the actual vignette solutions; tolerances reflect source rounding.
check('V00-01','covariance spectrum',np.linalg.eigvalsh([[10/3,8/3],[8/3,10/3]]),[2/3,6]); check('V00-02','rank ceilings',[min(3-1,7),min(15-1,7)],[2,7]);check('V00-03','absolute loading and contribution',[math.sqrt(1.44)*.5,100*.5**2],[.6,25]);check('V00-04','frequency and eligibility, emission and coverage',[300/375,375/500,84/90,84/100],[.8,.75,.9333,.84],.00005)
check('V01-04','residual loss',3*(4-math.sqrt(104)/3),1.801961,1e-6)
check('V03-04','corrected p and minimum',[(4+1)/(199+1),1/(199+1)],[.025,.005]);check('V03-05','emission, conditional, joint',[114/120,113/114,113/120],[.95,.99123,.94167],.00001)
check('V04-04','score distance',np.linalg.norm(np.array([6,2])/np.sqrt([4,1])),3.606,.001)
check('V06-03','clr distance',np.linalg.norm((np.log([2,3,5])-np.mean(np.log([2,3,5])))-(np.log([20,30,50])-np.mean(np.log([20,30,50])))),0)
check('V08-04','pixels',[round(85/25.4*600),round(65/25.4*600)],[2008,1535]);check('V10-04','reconstruction SSE',12-math.sqrt(104),1.80196,.00001)
check('V11-02','Ward increment',5*5/(5+5)*3**2,22.5);check('V11-04','ARI invariant',adjusted_rand_score([1,1,2,2],[7,7,3,3]),1)
check('V12-02','complete rows',24-3,21);check('V13-01','plots and readings',[4*6,4*6*3],[24,72]);check('V13-02','whole plots, subplots, water error df',[4*2,4*2*3,(4-1)*(2-1)],[8,24,3]);check('V13-03','design effect and equivalent row count',[1+4*.6,60/(1+4*.6)],[3.4,17.65],.005)
x=np.array([[0,0],[0,4],[2,0],[2,4]]); ev=np.linalg.eigvalsh(np.cov(x,rowvar=False));check('V14-01','leading variance share',ev[-1]/sum(ev),.8);check('V14-03','ordinary and weighted means',[np.mean([2,5,9]),np.average([2,5,9],weights=[1,2,3])],[16/3,6.5]);check('V14-04','equal-row/unit averages',[np.mean([2,4,10]),np.mean([np.mean([2,4]),10])],[16/3,6.5]);check('V14-05','log gap',math.log1p(5)-np.mean(np.log1p([1,9])),.29389,.00001)
check('V15-01','parameters and residual df',[1+4+5,30-(1+4+5)],[10,20]);check('V15-03','SE of difference',math.sqrt(.2**2+.3**2-2*.02),.3)
check('V16-01','standardized inertia',(3*2*4-1)*4,92);check('V16-02','effect and total shares',[15/(15+5),15/80,20/80],[.75,.1875,.25]);check('V16-03','sum squared norm',12+8+2*3,26)
check('V17-02','retained and full distance',[np.linalg.norm([0,0]),np.linalg.norm([0,0,5])],[0,5]);check('V19-01','global statistics', [sum((np.linalg.eigvalsh([[1,-.4],[-.4,1]])-1)**2),math.sqrt(sum((np.linalg.eigvalsh([[1,-.4],[-.4,1]])-1)**2)/2)],[.32,.4]);check('V20-01','variable geometry',[100*.4**2,math.sqrt(2.5)*.4,2.5*.4**2],[16,.63246,.4],.00001)
check('V21-01','critical cutoff and contribution',[.38*math.sqrt(2.5),100*.38**2],[.60083,14.44],.00001);check('V21-04','strict count bound',[math.ceil(F(3,4)/F(1,2)**2)-1,math.ceil(F(3,4)/F(7,10)**2)-1],[2,1]);check('V21-05','frequency and support',[245/350,350/500,245/500],[.7,.7,.49]);check('V22-01','weighted share',100*.7/3.5,20)
check('V23-01','distinct blocks',6*(1-(5/6)**6),3.990612,.000001);check('V23-05','eligibility',385/500,.77)
angles=np.radians([0,30]);check('V24-03','mean cos squared and projector norm',[np.mean(np.cos(angles)**2),math.sqrt(2*np.sum(np.sin(angles)**2))],[.875,.7071],.00001);check('V24-04','rotated covariance spectrum',np.linalg.eigvalsh([[1.5,.5],[.5,1.5]]),[1,2]);check('V25-02','type 7 interval',np.quantile([10,12,14,20,24],[.025,.975]),[10.2,23.6]);check('V25-03','coverage rates',[900/1000,855/900,855/1000],[.9,.95,.855]);check('V26-03','any and all',[1-10/100,30/100],[.9,.3])
check('V27-01','retained and full distance',[np.linalg.norm([3,4]),np.linalg.norm([3,4,12])],[5,13]);check('V27-02','Ward increment',2*3/5*(1-6)**2,30);check('V27-03','linkage updates',[(2*3+6*7)/8,(3+7)/2],[6,5]);check('V28-01','mean and minimum squared loss',[np.mean([0,1,2,12]),sum((np.array([0,1,2,12])-np.mean([0,1,2,12]))**2)],[3.75,92.75]);check('V28-05','hypergeometric probability',math.comb(995,50)/math.comb(1000,50),.77,.01)
check('V29-01','responsibilities',np.array([.7*.02,.3*.05])/(.7*.02+.3*.05),[.483,.517],.001);check('V29-02','fuzzy memberships', [1/(1+3**(-2)),1/(1+3**(-1))],[.9,.75]);check('V30-01','silhouette',(3-2)/3,1/3);check('V30-03','ARI',adjusted_rand_score([1,1,2,2],[1,2,1,2]),-.5);check('V31-03','best Jaccard',max(len(set('ABCD')&set(c))/len(set('ABCD')|set(c)) for c in ['ABE','CF']),.4);check('V31-04','joint support',200*(1-2*.99**100+.98**100),80,1)
check('V32-05','observed segments',sum(n-1 for n in [3,3,3,2]),7);check('V33-04','coassociation',18/30,.6);check('V34-01','loading, contribution, squared correlation',[math.sqrt(2.25)*(-.4),100*.4**2,2.25*.4**2],[-.6,16,.36]);check('V35-03','strict grid and persistence',[sum(F(i,100)<F(64,100) for i in range(50,71)),float((F(64,100)-F(50,100))/F(20,100))],[14,.7]);check('V35-05','squared correlations',sum(x*x for x in [.65,.66,.68]),1.3205);check('V36-03','reconstruction and scaled product',[np.dot([2,-1,.5],[.4,.1,-.2]),np.dot([2,-1,.5],3*np.array([.4,.1,-.2]))],[.6,1.8]);check('V37-01','pixel counts',[round(85*600/25.4)*round(65*600/25.4),round(85*1200/25.4)*round(65*1200/25.4)],[3082280,12333136]);check('V38-03','Rayleigh quotients',[np.array([1,s])@np.array([[1,.6],[.6,1]])@np.array([1,s])/2 for s in [1,-1]],[1.6,.4]);check('V39-02','planned replicates',.95*.05/.005**2,1900)
with Path(sys.argv[1]).open('w',newline='') as f:w=csv.DictWriter(f,fieldnames=rows[0]);w.writeheader();w.writerows(rows)
print('checks',len(rows),'passed',sum(x['passed'] for x in rows));print([x for x in rows if not x['passed']])
