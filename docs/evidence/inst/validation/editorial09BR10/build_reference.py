"""Independent numerical/graphical references; no pcaLab or R execution."""
from pathlib import Path
import sys,json,csv,hashlib,base64
import numpy as np,pandas as pd
import matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
from scipy.spatial.distance import pdist
import plotly.graph_objects as go
from plotly.offline import plot
P=Path(sys.argv[1]); O=Path(sys.argv[2]); F=O/'figuresR10'; D=O/'data'; H=O/'interactive'; [p.mkdir(parents=True,exist_ok=True) for p in [F,D,H]]
plt.rcParams.update({'font.size':10,'svg.fonttype':'none','svg.hashsalt':'pcaLab-R10','axes.spines.top':False,'axes.spines.right':False,'figure.facecolor':'white','axes.grid':True,'grid.alpha':.17})
cols=['#0072B2','#D55E00','#009E73','#CC79A7','#E69F00']; shapes=['o','s','^','D','v']; figrows=[]; nums=[]; checks={}
def metric(name,v,scope): nums.append({'metric':name,'value':float(v),'scope':scope})
def check(name,v): checks[name]=bool(v); assert v,name
def save(fig,ch,n,title,source):
 f=f'R10_{ch}_{n}.svg'; fig.suptitle(title,fontsize=12,fontweight='bold'); fig.tight_layout(rect=[0,0,1,.93]); fig.savefig(F/f,bbox_inches='tight',metadata={'Date':'2026-12-04'}); plt.close(fig); figrows.append({'chapter':ch,'figure':n,'file':f,'title':title,'source':source})
def pca(x,standard=True):
 z=x-x.mean(0); z=z/x.std(0,ddof=1) if standard else z; u,s,vt=np.linalg.svd(z,full_matrices=False); v=vt.T; return z,v,z@v,s*s/(len(x)-1)
t=np.tile(np.arange(1,6),5); b=np.repeat(np.arange(1,6),5); ids=[f'B{j:02d}-T{i:02d}' for i,j in zip(t,b)]
x=np.column_stack([2+.30*t+.08*b+.12*np.sin(t*b),30+3*np.sin(t)+.7*b+np.cos(t*b),2+.1*t+.1*np.cos(t*b),.4+.02*t*t+.03*np.sin(t*b)])
cn=['Yield_t_ha','Height_cm','Nitrogen_pct','Phosphorus_pct']; d=pd.DataFrame(x,columns=cn); d.insert(0,'block',[f'B{i}' for i in b]);d.insert(0,'treatment',[f'T{i}' for i in t]);d.insert(0,'observation_id',ids); d.to_csv(D/'teaching_lab_balanced.csv',index=False)
z,v,s,e=pca(x); pve=e/e.sum(); score=pd.DataFrame(s,columns=['PC1','PC2','PC3','PC4']);score.insert(0,'treatment',t);score.insert(0,'observation_id',ids);score.to_csv(D/'scores.csv',index=False)
m=np.vstack([x[t==i].mean(0) for i in range(1,6)]); sm=np.vstack([s[t==i].mean(0) for i in range(1,6)]); pd.DataFrame(sm,columns=['PC1','PC2','PC3','PC4']).assign(treatment=np.arange(1,6)).to_csv(D/'centroids.csv',index=False)
# 36: frozen coordinates, geometry, projection and vector scale.
fig=plt.figure(figsize=(8,5)); ax=fig.add_subplot(projection='3d')
for i in range(1,6): ax.scatter(*s[t==i,:3].T,color=cols[i-1],marker=shapes[i-1],label=f'T{i}',s=38)
ax.set(xlabel='PC1',ylabel='PC2',zlabel='PC3');ax.set_box_aspect((1.3,1,0.8));ax.set_zticks(np.linspace(s[:,2].min(),s[:,2].max(),3).round(2));ax.legend(loc='upper left',fontsize=8);save(fig,36,1,'Three score directions (display aspect adjusted)','scores.csv')
fig,axs=plt.subplots(1,3,figsize=(10,3.8))
for ax,(i,j) in zip(axs,[(0,1),(0,2),(1,2)]):
 for k in range(1,6): ax.scatter(s[t==k,i],s[t==k,j],color=cols[k-1],marker=shapes[k-1],s=24)
 ax.set(xlabel=f'PC{i+1}',ylabel=f'PC{j+1}',aspect='equal')
save(fig,36,2,'Orthogonal panels of the same coordinates','scores.csv')
fig,ax=plt.subplots(figsize=(7,4.5));
for k in range(1,6):
 for row in s[t==k]: ax.plot([row[0],sm[k-1,0]],[row[2],sm[k-1,2]],color=cols[k-1],alpha=.35)
 ax.scatter(s[t==k,0],s[t==k,2],color=cols[k-1],marker=shapes[k-1],s=25);ax.scatter(sm[k-1,0],sm[k-1,2],color=cols[k-1],marker='X',s=90,label=f'T{k}')
ax.set(xlabel='PC1',ylabel='PC3',aspect='equal');ax.legend(ncol=5,fontsize=8);save(fig,36,3,'Supplementary group centroids on observation geometry','scores.csv; centroids.csv')
fig,axs=plt.subplots(1,2,figsize=(9,4));
for ax,factor in zip(axs,[1,3]):
 ax.scatter(s[:,0],s[:,1],color='#888888',s=14,alpha=.55)
 for j,c in enumerate(cn): ax.annotate('',xy=factor*v[j,:2],xytext=(0,0),arrowprops={'arrowstyle':'->','color':cols[j]});ax.text(*(factor*v[j,:2]),f'V{j+1}',color=cols[j]);
 ax.set(xlabel='PC1',ylabel='PC2',title=f'Ray multiplier {factor}',aspect='equal',xlim=(-3.5,3.5),ylim=(-3,3))
pd.DataFrame(v,columns=['PC1','PC2','PC3','PC4']).assign(variable=cn).to_csv(D/'loadings.csv',index=False);save(fig,36,4,'Ray scaling changes the drawing, not the reconstruction','scores.csv; loadings.csv')
_,_,_,em=pca(m[:3]); _,_,_,e5=pca(m); fig,ax=plt.subplots(figsize=(7,4));ax.plot(range(1,4),em,'o-',label='3 profiles');ax.plot(range(1,5),e5,'s-',label='5 profiles');ax.set(xlabel='Component',ylabel='Eigenvalue',xticks=range(1,5));ax.legend();pd.DataFrame({'PC':range(1,5),'three_profiles':[*em,np.nan],'five_profiles':e5}).to_csv(D/'profile_rank.csv',index=False);save(fig,36,5,'Centered profile PCA has rank at most n − 1','profile_rank.csv')
check('three-profile rank <=2',np.sum(em>1e-10)<=2);check('score identity',np.allclose(s@v.T,z));check('projection metric',np.all(pdist(s[:,:3])<=pdist(s)+1e-12));check('ray scale identity',np.allclose(s[:,:3]@(3*v[:,:3]).T/3,s[:,:3]@v[:,:3].T));metric('first_three_pve',pve[:3].sum(),'balanced teaching data');metric('third_eigenvalue_three_profiles',em[2],'3 profiles');metric('third_eigenvalue_five_profiles',e5[2],'5 profiles')
traces=[]
for i in range(1,6):
 mask=t==i;traces.append(go.Scatter3d(x=s[mask,0],y=s[mask,1],z=s[mask,2],mode='markers',name=f'T{i}',text=np.array(ids)[mask],marker=dict(size=5,color=cols[i-1],symbol=['circle','square','diamond','cross','x'][i-1]),hovertemplate='%{text}<br>PC1 %{x:.3f}<br>PC2 %{y:.3f}<br>PC3 %{z:.3f}<extra></extra>'))
widget=go.Figure(traces);widget.update_layout(title='Independent Python illustration: frozen synthetic teaching scores',scene=dict(xaxis_title='PC1',yaxis_title='PC2',zaxis_title='PC3',aspectmode='data'),template='plotly_white',updatemenus=[dict(buttons=[dict(label='Data aspect',method='relayout',args=[{'scene.aspectmode':'data'}]),dict(label='Cube aspect',method='relayout',args=[{'scene.aspectmode':'cube'}])],x=0,y=1.12)]);widget.write_html(H/'frozen_scores_3d.html',include_plotlyjs=True,full_html=True,default_height='650px',div_id='pcalab-r10-scores'); file=H/'frozen_scores_3d.html'; fallback=base64.b64encode((F/'R10_36_2.svg').read_bytes()).decode('ascii'); page=file.read_text(); file.write_text(page.replace('</body>', '<section style="max-width:1100px;margin:2rem auto;padding:1rem;font:16px system-ui;line-height:1.5"><h2>Static companion (works without WebGL)</h2><p>Independent reference, not output of pcaLab in R. If WebGL is unavailable, use the orthogonal projections below. The interactive view contains the same 25 constructed score rows. Rotate or change aspect only to explore the stored geometry.</p><img alt="Three orthogonal score projections" style="width:100%;height:auto" src="data:image/svg+xml;base64,'+fallback+'"></section></body>'))
# 37: exact physical conversion and editorial tests.
rows=[]
for w,h in [(85,65),(180,120),(254,142.875)]:
 for dpi in [150,300,600,1200]:
  px,py=np.rint(np.array([w,h])/25.4*dpi).astype(int);rows.append([w,h,dpi,px,py,px*py,px*py*4/2**20])
res=pd.DataFrame(rows,columns=['width_mm','height_mm','dpi','width_px','height_px','pixels','rgba_MiB']);res.to_csv(D/'export_dimensions.csv',index=False)
fig,ax=plt.subplots(figsize=(7,4));
for w,g in res.groupby('width_mm'):ax.plot(g.dpi,g.width_px,'o-',label=f'{w:g} mm')
ax.set(xlabel='Requested dpi',ylabel='Pixel width');ax.legend();save(fig,37,1,'Physical width determines raster dimensions','export_dimensions.csv')
fig,ax=plt.subplots(figsize=(7,4));
for w,g in res.groupby('width_mm'):ax.plot(g.dpi,g.rgba_MiB,'o-',label=f'{w:g} mm')
ax.set(xlabel='Requested dpi',ylabel='Uncompressed RGBA MiB');ax.legend();save(fig,37,2,'Pixel buffer size grows quadratically with dpi','export_dimensions.csv')
fig,axs=plt.subplots(1,2,figsize=(9,4));
for ax,gray in zip(axs,[False,True]):
 for k in range(1,6): ax.scatter(s[t==k,0],s[t==k,1],edgecolors=('#333333' if gray else cols[k-1]),marker=shapes[k-1],label=f'T{k}',s=32,facecolors='none' if gray else cols[k-1]);
 ax.set(xlabel='PC1',ylabel='PC2',title='Shape + grayscale' if gray else 'Shape + colour',aspect='equal');ax.legend(fontsize=7)
save(fig,37,3,'Redundant group encoding survives grayscale','scores.csv')
fig,axs=plt.subplots(1,2,figsize=(9,4));
for ax,aspect in zip(axs,['equal','auto']): ax.scatter(s[:,0],s[:,1],s=20,color=cols[0]);ax.set(xlabel='PC1',ylabel='PC2',aspect=aspect,title=f'{aspect.capitalize()} units',xlim=(-4,4),ylim=(-2,2))
save(fig,37,4,'Axis scaling can change apparent cluster shape','scores.csv')
fig,ax=plt.subplots(figsize=(7,4));sizes=np.array([7,9,11,16]); ax.plot(sizes,sizes/72*25.4,'o-',color=cols[0]);ax.set(xlabel='Nominal font size (pt)',ylabel='Nominal size (mm)',xticks=sizes);pd.DataFrame({'points':sizes,'mm':sizes/72*25.4}).to_csv(D/'font_units.csv',index=False);save(fig,37,5,'Point size is a physical specification, not a legibility guarantee','font_units.csv')
r=res[(res.width_mm==180)&(res.dpi==600)].iloc[0];check('raster 180x120',int(r.width_px)==4252 and int(r.height_px)==2835);metric('double_column_600_width_px',r.width_px,'export specification');metric('double_column_600_height_px',r.height_px,'export specification');metric('double_column_600_RGBA_MiB',r.rgba_MiB,'uncompressed buffer only')
# 38: mirror exact deterministic lab formula; separate independent implementation.
xkg=x.copy();xkg[:,0]*=1000; xo=x.copy();xo[0,0]+=30
scenarios={'balanced':x,'mixed_units':xkg,'outlier':xo};spec=[]; rec=[]; ray=[]; resid=[]
for name,xx in scenarios.items():
 for std in [False,True]:
  zz,vv,ss,ee=pca(xx,std); pp=ee/ee.sum();
  for k in range(4):spec.append([name,std,k+1,ee[k],pp[k]])
  for k in range(1,5):rec.append([name,std,k,np.sqrt(np.mean((zz-ss[:,:k]@vv[:,:k].T)**2))])
  if std:
   theta=np.arange(181);vv2=np.c_[np.cos(np.deg2rad(theta)),np.sin(np.deg2rad(theta))]; vvvar=np.einsum('ij,jk,ik->i',vv2,np.cov(zz[:,:2],rowvar=False),vv2)
   for a,val in zip(theta,vvvar):ray.append([name,a,val])
   residual=((zz-ss[:,:2]@vv[:,:2].T)**2).sum(1)
   for id,rr in zip(ids,residual):resid.append([name,id,rr])
sp=pd.DataFrame(spec,columns=['scenario','standardize','component','eigenvalue','pve']);sp.to_csv(D/'lab_spectra.csv',index=False);rr=pd.DataFrame(rec,columns=['scenario','standardize','rank','rmse']);rr.to_csv(D/'lab_reconstruction.csv',index=False);ra=pd.DataFrame(ray,columns=['scenario','angle','variance']);ra.to_csv(D/'lab_projection.csv',index=False);rs=pd.DataFrame(resid,columns=['scenario','observation_id','squared_residual']);rs.to_csv(D/'lab_residuals.csv',index=False)
fig,axs=plt.subplots(1,2,figsize=(9,4));
for ax,std in zip(axs,[False,True]):
 for name in ['balanced','mixed_units']:g=sp[(sp.scenario==name)&(sp.standardize==std)];ax.plot(g.component,g.pve,'o-' if name=='balanced' else 's--',label=name)
 ax.set(xlabel='PC',ylabel='Variance fraction',title='Correlation' if std else 'Covariance',xticks=range(1,5));ax.legend(fontsize=8)
save(fig,38,1,'Unit conversion affects covariance but not correlation PCA','lab_spectra.csv')
fig,ax=plt.subplots(figsize=(7,4));
for name,g in ra.groupby('scenario'):ax.plot(g.angle,g.variance,label=name)
ax.set(xlabel='Projection angle (degrees)',ylabel='Variance of projection');ax.legend();save(fig,38,2,'Rayleigh variance in the first two processed variables','lab_projection.csv')
fig,ax=plt.subplots(figsize=(7,4));
for name,g in rr[rr.standardize].groupby('scenario'):ax.plot(g['rank'],g.rmse,'o-',label=name)
ax.set(xlabel='Retained rank',ylabel='Processed-scale RMSE',xticks=range(1,5));ax.legend();save(fig,38,3,'Optimal reconstruction error decreases with rank','lab_reconstruction.csv')
fig,axs=plt.subplots(1,2,figsize=(9,4));
for ax,name in zip(axs,['balanced','outlier']):g=rs[rs.scenario==name];ax.scatter(range(1,26),g.squared_residual,c=[cols[1]]+[cols[0]]*24);ax.set(xlabel='Row index (same IDs)',ylabel='Squared residual',title=name)
save(fig,38,4,'Injected extreme row remains in the analysis','lab_residuals.csv')
gaps=np.geomspace(.001,1,100); eps=.05; angles=.5*np.arctan2(2*eps,gaps)*180/np.pi;pd.DataFrame({'gap':gaps,'axis_angle_deg':angles,'projector_distance':0}).to_csv(D/'lab_tied_axes.csv',index=False);fig,ax=plt.subplots(figsize=(7,4));ax.semilogx(gaps,angles,label='Individual axis rotation');ax.axhline(0,ls='--',color=cols[1],label='Joint subspace unchanged');ax.set(xlabel='Initial eigengap',ylabel='Angle (degrees)');ax.legend();save(fig,38,5,'Near ties amplify directional sensitivity','lab_tied_axes.csv')
check('correlation units invariant',np.allclose(pca(x)[3],pca(xkg)[3]));check('rmse monotone',all(np.all(np.diff(g.rmse)<=1e-12) for _,g in rr.groupby(['scenario','standardize'])));check('all rows preserved',len(rs)==75);metric('lab_covariance_PC1_original',sp.query('scenario=="balanced" and standardize==False and component==1').pve.iloc[0],'constructed lab');metric('lab_covariance_PC1_kg',sp.query('scenario=="mixed_units" and standardize==False and component==1').pve.iloc[0],'constructed lab');metric('angle_gap_0.02',.5*np.arctan2(.1,.02)*180/np.pi,'two-axis analytical example')
# 39: reanalyse stored pilot tables (no new Monte Carlo claim).
ref=P/'inst/validation/benchmark09A/reference';g=pd.read_csv(ref/'oracle_geometry.csv'); c=pd.read_csv(ref/'oracle_clustering.csv'); h=pd.read_csv(ref/'pilot_summary.csv');p=pd.read_csv(ref/'pilot_replicates.csv');
for name,a in [('oracle_geometry',g),('oracle_clustering',c),('pilot_summary',h),('pilot_replicates',p)]:a.to_csv(D/(name+'.csv'),index=False)
q=g[g['case'].isin(['separated_uv','near_tie_uv','exact_tie_uv','outlier_uv','mixed_units_uv'])];fig,ax=plt.subplots(figsize=(8,4));
for _,row in q.iterrows():ax.plot(range(1,5),[row[f'e{i}'] for i in range(1,5)],'o-',label=row['case'])
ax.set(xlabel='PC',ylabel='Eigenvalue',xticks=range(1,5));ax.legend(fontsize=8);save(fig,39,1,'Independent geometry oracles: contrasting spectra','oracle_geometry.csv')
fig,axs=plt.subplots(1,2,figsize=(9,4),sharey=True)
for ax,(name,a) in zip(axs,c.groupby('scenario')):
 for j,(_,row) in enumerate(a.iterrows()): ax.scatter(row.coverage,row.ari_grouped,label=row.method,marker=shapes[j],color=cols[j],s=48)
 ax.set(xlabel='Coverage',ylabel='Conditional ARI',title=name.replace('_',' '),xlim=(.79,1.03),ylim=(-.03,.64));ax.legend(fontsize=8,loc='upper left')
save(fig,39,2,'Clustering quality must be interpreted with coverage','oracle_clustering.csv')
lab=[('NT' if s=='near_tie' else 'SEP')+' '+('joint' if 'communality' in m else 'PC1') for s,m in zip(h.scenario,h.metric)];fig,ax=plt.subplots(figsize=(8,4));ii=np.arange(len(h));ax.scatter(ii-.15,h.report_rate,label='Emission',marker='s');ax.errorbar(ii,h.conditional_coverage,yerr=1.96*h.coverage_mcse,fmt='o',label='Conditional coverage ± 1.96 MCSE');ax.scatter(ii+.15,h.reported_and_covered,marker='^',label='Emitted and covered');ax.axhline(.95,color='gray',ls='--');ax.set(xticks=ii,xticklabels=lab,ylabel='Fraction',ylim=(.8,1.03));ax.legend(fontsize=8);save(fig,39,3,'Pilot uncertainty: report all three denominators','pilot_summary.csv')
p['width']=p.upper-p.lower;fig,axs=plt.subplots(1,2,figsize=(9,4));
for ax,(target,group) in zip(axs,h.groupby('metric')):
 arrays=[p[(p.scenario==sc)&(p.metric==target)].width.dropna().values for sc in group.scenario]; ax.boxplot(arrays,tick_labels=['Near tie' if sc=='near_tie' else 'Separated' for sc in group.scenario],showfliers=True); ax.set(ylabel='Width (fraction)' if 'communality' in target else 'Width (percentage points)',title='Joint communality' if 'communality' in target else 'PC1 contribution')
save(fig,39,4,'Pilot interval widths among emitted intervals','pilot_replicates.csv')
M=np.array([120,250,500,1000,2000,5000]); mc=np.sqrt(.95*.05/M);pd.DataFrame({'M':M,'mcse_at_095':mc}).to_csv(D/'mcse_planning.csv',index=False);fig,ax=plt.subplots(figsize=(7,4));ax.plot(M,mc,'o-',color=cols[0]);ax.set(xlabel='Independent Monte Carlo samples',ylabel='MCSE at coverage 0.95',xscale='log');save(fig,39,5,'Planning Monte Carlo precision, not bootstrap B','mcse_planning.csv')
check('conditional times emission equals joint',np.allclose(h.conditional_coverage*h.report_rate,h.reported_and_covered));check('coverage equals grouped/n',np.allclose(c.coverage,c.grouped/c.n));check('pilot MCSE',np.allclose(h.coverage_mcse,np.sqrt(h.conditional_coverage*(1-h.conditional_coverage)/h.reported)));check('geometry reconstruction',np.allclose(g.pve2+g.reconstruction_rel_sse,1));metric('near_tie_PC1_conditional_coverage',113/114,'stored 09A pilot');metric('near_tie_PC1_joint_coverage',113/120,'stored 09A pilot');metric('MCSE_M1000_at_095',np.sqrt(.95*.05/1000),'design calculation')
pd.DataFrame(figrows).to_csv(O/'figure_inventory.csv',index=False);pd.DataFrame(nums).to_csv(O/'numeric_reference.csv',index=False);(O/'numeric_checks.json').write_text(json.dumps(checks,indent=2));print(len(figrows),len(nums),len(checks))
