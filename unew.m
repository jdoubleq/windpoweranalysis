%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Basic input%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Note that here some values and some parameters might not be consistent with the paper and%
%%% you can update and change it as you like%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

year = 20; 
num = 365;
n = 33;

D = zeros(1,year*num);

disasters = 12/365;
meanmainday = 5.5; stdmainday = 0.5;

d1 = [0.0002 0.008 0.0227 0.0242 0.0225 0.0339 0.0423 0.029 0.0617 0.0813 0.0994 0.1394 0.1839 0.1115 0.0765 0.008 0.0051 0.0019 0.0012 0.001 0.0017 0.0031 0.0097 0.0317]; 
d2 = [7 5 5 5 5 4 5 6 7 7 8 9.5 10 8.5 8.5 6.5 4.6 2.6 8 5 6.4 5.2 4.5 3.9]; %scale parameter 
tem = 2*ones(24); 
d3 = tem(1,:);
dire = [d1;d2;d3];

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% wind turbine configuration %%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

vin = 3; vrate = 13.7; vout = 27; rou = 1.204; R = 33; cp = 0.5; prate = 1580000;

N = 1e5;
maintenance_times = [linspace(0,0,N)];
W = [linspace(0,0,N)];
I=zeros(4,N);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Power generation simulations %%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

for circle_num = 1:N
    p = 0;
    i = 1;
    while i > 0
        D(i) = 0;
        S = rand();
        r1 = rand();
        temp = 0; 
        for j = 1:1:24
            temp = temp + dire(1,j); 
            if(r1 > temp) 
                c = dire(2,j); k = dire(3,j); 
                break; 
            end
        end
        r2 = wblrnd(c,k);
 
        if S < disasters
            D(i) = 1;
            maintenance_days = ceil(lognrnd(meanmainday,stdmainday));
            if i+maintenance_days < year*num
                D(i+1:i+maintenance_days) = 2;
                i = i+maintenance_days+1;
            else
                D(i+1:7300) = 2;
                break;
            end
        else
             if(r2 <= vin) 
                p = p+0;
                if i < year*num
                    i = i+1;
                else
                    break;
                end
             elseif(r2 <= vrate) 
                p = p+0.5*rou*pi*R^2*cp*r2^3 + normrnd(0,sqrt(2000)); 
                if i < year*num
                    i = i+1;
                else
                    break;
                end
             elseif(r2 <= vout)
                p = p+prate;
                if i < year*num
                    i = i+1;
                else
                    break;
                end
             else
                p = p+0;
                if i < year*num
                    i = i+1;
                else
                    break;
                end
             end
        end
    end
    
    maintenance_times(1,circle_num) = sum(D(:)==1);
    W(1,circle_num) = p;
end
 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%% This is the RN for carbon emission factor of the items %%%%%%%%
%%% It's just the example (some might be not consistent with thepaper)%
%%% you can change it following your model%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

aluminium = wblrnd(8.43847,1.38596,[1,N]); copper = random('Loglogistic',1.16751,0.32497,[1,N]); steel = exprnd(0.48933,[1,N])+1.33942; iron = normrnd(1.64100,0.37069,[1,N]);
zinc = evrnd(3.18259,0.35956,[1,N]); lead = random('Loglogistic',-0.02004,0.61604,[1,N]); steel_bar = lognrnd(0.15349, 0.57459,[1,N]); chromium_steel = lognrnd(1.19629, 0.69050,[1,N]);
stainless_steel = lognrnd(1.38087,0.43404,[1,N]); galvanized_steel = normrnd(2.34,0.23,[1,N]); galvanized_flat_iron = normrnd(1.81,0.18,[1,N]); cast_iron = lognrnd(0.46709,0.21035,[1,N]);
silica = lognrnd(1.03395,1.58532,[1,N]); concrete = lognrnd(-3.02110,0.76527,[1,N])+0.09021; glass = lognrnd(0.00270,0.42469,[1,N]); fibreglass = lognrnd(0.85040,0.44741,[1,N]);
GFRP = normrnd(7.64000,0.79674,[1,N]); resin = lognrnd(0.72780,0.58355,[1,N])+2.01681; rubber = lognrnd(1.06784,0.079012,[1,N]); PVC = wblrnd(3.60947,2.79211,[1,N]);
polyethylene = wblrnd(2.59999,2.11153,[1,N]); ceramic = wblrnd(512.48885,7137.74976,[1,N])-511.49196; wood = lognrnd(0.26708,1.25179,[1,N]); adhesive = ognrnd(1.89146,0.77113,[1,N]);
paint = wblrnd(2.74800,1.92141,[1,N]);  transformer_oil = gamrnd(1.01933,0.16024,[1,N]); anticorrosive_coating = lognrnd(-0.10784,1.50380,[1,N]);
asphalt = normrnd(2.96,0.30,[1,N]); pitch = 2.956*ones(1,N); diesel_t = lognrnd(-1.60830,1.15498,[1,N]); diesel_c = random('Loglogistic',-1.20379,0.44827,[1,N]);
gasoline = normrnd(3.136,0.31,[1,N]); electricity = gamrnd(0.91173,0.35646,[1,N]); sand = unifrnd(0,0.00234,[1,N]); stone = unifrnd(0,0.0131,[1,N]); water = gamrnd(0.51099,0.04320,[1,N]);
lubricating_oil = lognrnd(-0.79593,1.53878,[1,N]); hydraulic_oil = lognrnd(-1.86485,1.34147,[1,N]); antifreeze = normrnd(0.51500,0.00707,[1,N]);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Vectors of the materials in different phases%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

F1 = [aluminium; copper; steel; iron; zinc; lead; steel_bar; chromium_steel; stainless_steel; galvanized_steel; galvanized_flat_iron; cast_iron; silica;
    concrete; glass; fibreglass; GFRP; resin; rubber; PVC; polyethylene; ceramic; wood; adhesive; paint; transformer_oil; anticorrosive_coating; asphalt; pitch];
F2 = [diesel_t; diesel_t];
F3 = [diesel_c; gasoline; electricity; sand; stone; water; concrete; steel];
F4 = [fibreglass; resin; wood; adhesive; paint; silica; steel; copper; aluminium; iron; galvanized_steel; galvanized_flat_iron; resin; transformer_oil;
    water; lubricating_oil; hydraulic_oil; antifreeze];
F5 = [aluminium; steel; steel_bar; iron; copper; zinc; lead; chromium_steel; stainless_steel; cast_iron; galvanized_steel; galvanized_flat_iron];
Fp = abs(F1); Ft = abs(F2); Fc = abs(F3); Fo = abs(F4); Fd = abs(F5);

d5 = 0.05; d10 = 0.1; d20 = 0.2; d40 = 0.4; d = [d5,d10,d20,d40];
Ep = zeros(4,N); Et = zeros(4,N); Ec = zeros(4,N); Eo = zeros(4,N); Ed = zeros(4,N); E = zeros(4,N); E50 = zeros(4,N); E90 = zeros(4,N);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%Quantity of the materials during production phase%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

Qpsteel = 4904627+84927.2+10000.92+952.8112+4325.429+56377.6; Qpiron = 852439+58404.31;
Qpcopper = 744205.8+47279.81+369.6008+35663.59; Qpsilica = 3271.124+642.2367+206.4162+171.0177;
Qpfiberglass = 328592.7; Qpresin = 492523.5+4917.47+1156.491; Qptransformeroil = 80813; Qpgalvanizedsteel = 4667.85+10800;
Qpgalvanizedflatiron = 5020.785; Qpaluminium = 17101.6+471.4486; Qpsteelbar = 43604.72; Qpconcrete = 65.048*2400; Qpceramic = 704.0816; Qpglass = 1314.286;
Qpanticorrosioncoat = 5733; Qppitch = 20724.8;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%Quantity of the materials during construction phase%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

Qcconcrete = 18317.6*2400; Qcsteel = 1377140; Qcsand = 13563000; Qcstone = 24100000; Qcdiesel = 65297.32; Qcgasoline = 4256.95; Qcelectricity = 71589.6; Qcwater = 36500000;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% GHG emission simulations %%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

for k = 1:length(d)

    C1 = [normrnd(Qpaluminium,Qpaluminium*d(k),[1,N]); normrnd(Qpcopper,Qpcopper*d(k),[1,N]); normrnd(Qpsteel,Qpsteel*d(k),[1,N]); normrnd(Qpiron,Qpiron*d(k),[1,N]);
        0*normrnd(5075,5075*d(k),[1,N]); 0*normrnd(189375,189375*d(k),[1,N]); normrnd(Qpsteelbar,Qpsteelbar*d(k),[1,N]); 0*normrnd(51025,51025*d(k),[1,N]);
        0*normrnd(550000,550000*d(k),[1,N]); normrnd(Qpgalvanizedsteel,Qpgalvanizedsteel*d(k),[1,N]); normrnd(Qpgalvanizedflatiron,Qpgalvanizedflatiron*d(k),[1,N]);
        0*normrnd(880000,880000*d(k),[1,N]); normrnd(Qpsilica,Qpsilica*d(k),[1,N]); normrnd(Qpconcrete,Qpconcrete*d(k),[1,N]); normrnd(Qpglass,Qpglass*d(k),[1,N]);
        normrnd(Qpfiberglass,Qpfiberglass*d(k),[1,N]); 0*normrnd(75000,75000*d(k),[1,N]); normrnd(Qpresin,Qpresin*d(k),[1,N]); 0*normrnd(2500,2500*d(k),[1,N]);
        0*normrnd(87500,87500*d(k),[1,N]); 0*normrnd(34500,34500*d(k),[1,N]); normrnd(Qpceramic,Qpceramic*d(k),[1,N]); 0*normrnd(65669.8,65669.8*d(k),[1,N]);
        0*normrnd(150493.29,150493.29*d(k),[1,N]); 0*normrnd(54724.83,54724.83*d(k),[1,N]); normrnd(Qptransformeroil,Qptransformeroil*d(k),[1,N]);
        normrnd(Qpanticorrosioncoat,Qpanticorrosioncoat*d(k),[1,N]); 0*normrnd(20724.8,20724.8*d(k),[1,N]); normrnd(Qppitch,Qppitch*d(k),[1,N])];
    C2 = [normrnd(10184.069,10184.069*d(k),[1,N])*235; normrnd(396.369,396.369*d(k),[1,N])*222];
    C3 = [normrnd(Qcdiesel,Qcdiesel*d(k),[1,N]); normrnd(Qcgasoline,Qcgasoline*d(k),[1,N]); normrnd(Qcelectricity,Qcelectricity*d(k),[1,N]);
        normrnd(Qcsand,Qcsand*d(k),[1,N]); normrnd(Qcstone,Qcstone*d(k),[1,N]); normrnd(Qcwater,Qcwater*d(k),[1,N]); normrnd(Qcconcrete,Qcconcrete*d(k),[1,N]);
        normrnd(Qcsteel,Qcsteel*d(k),[1,N])];
    C4 = [normrnd(109530.9,109530.9*d(k),[1,N]); normrnd(164174.5,164174.5*d(k),[1,N]); normrnd(21889.9,21889.9*d(k),[1,N]); normrnd(50164.4,50164.4*d(k),[1,N]);
        normrnd(18241.6,18241.6*d(k),[1,N]); normrnd(152.9,152.9*d(k),[1,N]); normrnd(15031.1,15031.1*d(k),[1,N]); normrnd(12497,12497*d(k),[1,N]); normrnd(2636,2636*d(k),[1,N]);
        normrnd(8760.6,8760.6*d(k),[1,N]); normrnd(700.2,700.2*d(k),[1,N]); normrnd(753.1,753.1*d(k),[1,N]); normrnd(911.1,911.1*d(k),[1,N]);
        normrnd(12122,12122*d(k),[1,N]); normrnd(38325000,38325000*d(k),[1,N]); normrnd(126819,126819*d(k),[1,N]); normrnd(4900.5,4900.5*d(k),[1,N]);
        normrnd(29700,29700*d(k),[1,N])];
    C5 = [normrnd(17573.0486,17573.0486*d(k),[1,N]); normrnd(6438351.9602,6438351.9602*d(k),[1,N]); normrnd(43604.72,43604.72*d(k),[1,N]); normrnd(910843.31,910843.31*d(k),[1,N]);
        normrnd(827518.8008,827518.8008*d(k),[1,N]); normrnd(5075,5075*d(k),[1,N]); normrnd(189375,189375*d(k),[1,N]); normrnd(51025,51025*d(k),[1,N]);
        normrnd(550000,550000*d(k),[1,N]); normrnd(785500,785500*d(k),[1,N]); normrnd(15467.85,15467.85*d(k),[1,N]); normrnd(5020.785,5020.785*d(k),[1,N])];
    Cp = abs(C1); Ep1 = Fp.*Cp; Ep_num = sum(Ep1);
    
    Ct = abs(C2); Et1 = Ft.*Ct; Et_num = sum(Et1);
    
    Cc = abs(C3); Ec1 = Fc.*Cc; Ec_num=sum(Ec1);
    
    Co = abs(C4); Eo1 = Fo.*Co; Eo_num = maintenance_times.*Ep_num*0.019; 

    Cd = abs(C5); Ed1 = 0; Ed_num = 0.5*Ec_num-Ed1;

    E_num = Ep_num+Et_num+Ec_num+Eo_num+Ed_num;
  
    Ed1_50 = sum((Fd.*Cd)*0.5); Ed1_90 = sum((Fd.*Cd)*0.9);
    Ed_0 = 0.5*Ec_num; Ed_50 = 0.5*Ec_num-Ed1_50; Ed_90 = 0.5*Ec_num-Ed1_90;    
    E_0 = Ep_num+Et_num+Ec_num+Eo_num+Ed_0; E_50=Ep_num+Et_num+Ec_num+Eo_num+Ed_50; E_90=Ep_num+Et_num+Ec_num+Eo_num+Ed_90;
    E5 = [Ep_num;Et_num;Ec_num;Eo_num;Ed_50]; Ed_5 = [Ed_0;Ed_50;Ed_90]; E_5 = [E_0;E_50;E_90];
    
    if k == 1
        Ep1_5 = Ep1; Et1_5 = Et1; Ec1_5 = Ec1;Eo1_5 = Eo1; Ed1_5 = Ed1;
    
        Ed1_50 = sum((Fd.*Cd)*0.5); Ed1_90 = sum((Fd.*Cd)*0.9);
        Ed_0 = 0.5*Ec_num; Ed_50 = 0.5*Ec_num-Ed1_50; Ed_90 = 0.5*Ec_num-Ed1_90;
        
        E_0 = Ep_num+Et_num+Ec_num+Eo_num+Ed_0; E_50 = Ep_num+Et_num+Ec_num+Eo_num+Ed_50; E_90 = Ep_num+Et_num+Ec_num+Eo_num+Ed_90;
        
        E5 = [Ep_num;Et_num;Ec_num;Eo_num;Ed_50]; Ed_5 = [Ed_0;Ed_50;Ed_90];
    
        TJ_E5 = [mean(E5,2),median(E5,2),std(E5,0,2),max(E5,[],2),min(E5,[],2),[skewness(E5')]'];
        TJ_Ep1_5 = [mean(Ep1,2),median(Ep1,2),std(Ep1,0,2),max(Ep1,[],2),min(Ep1,[],2),[skewness(Ep1')]'];
        TJ_Et1_5 = [mean(Et1,2),median(Et1,2),std(Et1,0,2),max(Et1,[],2),min(Et1,[],2),[skewness(Et1')]'];
        TJ_Ec1_5 = [mean(Ec1,2),median(Ec1,2),std(Ec1,0,2),max(Ec1,[],2),min(Ec1,[],2),[skewness(Ec1')]'];
        TJ_Eo1_5 = [mean(Eo1,2),median(Eo1,2),std(Eo1,0,2),max(Eo1,[],2),min(Eo1,[],2),[skewness(Eo1')]'];
        TJ_Ed1_5 = [mean(((Fd.*Cd)*0.5),2),median(((Fd.*Cd)*0.5),2),std(((Fd.*Cd)*0.5),0,2),max(((Fd.*Cd)*0.5),[],2),min(((Fd.*Cd)*0.5),[],2),[skewness(((Fd.*Cd)*0.5)')]'];
        TJ_Ed_5 = [mean(Ed_5,2),median(Ed_5,2),std(Ed_5,0,2),max(Ed_5,[],2),min(Ed_5,[],2),[skewness(Ed_5')]'];
        TJ_E_5 = [mean(E_5,2),median(E_5,2),std(E_5,0,2),max(E_5,[],2),min(E_5,[],2),[skewness(E_5')]'];
    end
    
    Ep(k,:) = Ep_num; Et(k,:) = Et_num; Ec(k,:) = Ec_num; Eo(k,:) = Eo_num; Ed(k,:) = Ed_num;
    E(k,:) = E_0;
    E50(k,:) = E_50; E90(k,:) = E_90;
end

I50 = zeros(4,N); I90 = zeros(4,N);
for a = 1:4
    I(a,:) = 1000*E(a,:)./(W/1000*24*33); I50(a,:) = 1000*E50(a,:)./(W/1000*24*33); I90(a,:) = 1000*E90(a,:)./(W/1000*24*33);
end

%%%%%%%%%%%%%%%%%%%%%%%
%%% Finalization %%%%%%
%%%%%%%%%%%%%%%%%%%%%%%

TJ_Ep = [mean(Ep,2),median(Ep,2),std(Ep,0,2),max(Ep,[],2),min(Ep,[],2),[skewness(Ep')]']; TJ_Et = [mean(Et,2),median(Et,2),std(Et,0,2),max(Et,[],2),min(Et,[],2),[skewness(Et')]'];
TJ_Ec = [mean(Ec,2),median(Ec,2),std(Ec,0,2),max(Ec,[],2),min(Ec,[],2),[skewness(Ec')]']; TJ_Eo = [mean(Eo,2),median(Eo,2),std(Eo,0,2),max(Eo,[],2),min(Eo,[],2),[skewness(Eo')]'];
TJ_Ed = [mean(Ed,2),median(Ed,2),std(Ed,0,2),max(Ed,[],2),min(Ed,[],2),[skewness(Ed')]']; TJ_E = [mean(E,2),median(E,2),std(E,0,2),max(E,[],2),min(E,[],2),[skewness(E')]'];
TJ_I = [mean(I,2),median(I,2),std(I,0,2),max(I,[],2),min(I,[],2),[skewness(I')]'];

TJ_W = [mean(W,2),median(W,2),std(W,0,2),max(W,[],2),min(W,[],2),[skewness(W')]'];