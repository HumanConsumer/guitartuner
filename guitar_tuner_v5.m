
m = mobiledev;  % after being connected comment out this line           
m.MicrophoneEnabled = 1;
%dont forget 'MATLAB Support Package for NAME-YOUR-OPERATING-SYSTEM-IOS-OR-ANDROID Sensors'


%function x = getFrame(m, N);
%x = readAudio(m, N, "latest");
%x = x(:,1);
%end
%N is how many samples to grap

% m.Logging = 1;
% pause(3) %talk or something
% m.Logging = 0;
% 
% x = readAudio(m);
% size(x)                      
% plot(x(:,1)); title('type shit')
% sound(x(:,1), fs    
%TEST

fs = m.Microphone.SampleRate;
%%
filenames = {'1st string E4', '2nd string B3', '3rd string G3', '4th string D3', '5th string A2', '6th string E2'};
note_freq = {329.63,246.94,196,146.83,110,82.41};
duration = 0.5; % sample duration in seconds
calibTime = 2; %recording time for calibrating
%fs=44100;
figure; % start figure 
xlim([0, 2]); % lock axis
ylim([-50, 50]);
xlabel('');
ylabel('Deviation');
xticks([]);
ylim manual;

h = animatedline('Marker','o'); % draw animated line as 1 point at a time
grid on;

nodes = ["C", "C#","D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]; %array of notes


Label = text(0.8,40,'Note: --'); % display current note
% n: the function makes a 2nd order???
%4th-order Butterworth bandpass filter, 70 Hz lower cutoff, 1200 Hz higher cutoff
[b, a] = butter(2, [70 1200]/(fs/2), 'bandpass');  

j = 0;
%%
while j==0
    input('Press Enter for calibration and keep quiet ');
    m.Logging = 1; 
    pause(calibTime); 
    m.Logging = 0;
    x = readAudio(m);
    audiowrite('sil.wav', x(:,1), fs);

    j=1;


end
%%
copyfile('sil.wav','C:\Users\arina\Desktop\E26\DSP\tuner_fin\samples\');
s = audioread('sil.wav');
s = filter(b, a, s);
thr = 4 * rms(s);

%%
input(['Press Enter and play string']);
j=2;
while j > 1 
    %input(['Press Enter and play string']);
    m.Logging = 1; 
    pause(duration); 
    m.Logging = 0;
    x = readAudio(m);
    audiowrite('sample.wav', x(:,1), fs);
    copyfile('sample.wav','C:\Users\arina\Desktop\E26\DSP\tuner_fin\samples\');
%sound(x(:,1), fs)
    %%                                      % n: added samples folder to path
    data=audioread("C:\Users\arina\Desktop\E26\DSP\tuner_fin\samples\sample.wav"); %put your repository folder where the matlab file is stored
    dataL=length(data);



%%
%zero padding so the fft will work efficient
    p = nextpow2(dataL);
    n = 2^p;
    Y = fft(data,n);
    

    f = fs*(0:(n/2))/n;
    G = abs(Y/sqrt(n)).^2;

%% 
    filt = filter(b, a, data);
    
    % n: if the root mean average is below threshold, set flag
    if rms(filt) < thr
        silent = true;
    else 
        silent = false;
    end


    filtL = length(filt);
    %%
    %t = (0:dataL-1)/fs;
    %figure
    %subplot(2,1,1); plot(t, data);  title('raw sample')      
    %xlabel('Time (s)')
    %subplot(2,1,2); plot(t, filt); title('filtered sample')
    %xlabel('Time (s)')
    
    %%
    X = fft(filt,n);
    H = abs(X/sqrt(n)).^2;


    %plots to see if filter is working or not
    
    %figure
    %subplot(2,1,1)
    %plot(f, G(1:n/2+1))
    %xlim([0 1500]); xlabel('Frequency (Hz)'); 
    %title('Spectrum of the raw Sample')
    %subplot(2,1,2)
    %plot(f, H(1:n/2+1))
    %xlim([0 1500]); xlabel('Frequency (Hz)'); 
    %title('Spectrum of the filtered Sample')
    


    [k,i]=max(H,[],1,"linear"); %finds the maxima in the sampled data at index i

    %% n: matlab counts from 1 so we need to go 1 back
    f0=((i-1)*fs/n); %scales the index position to the fundamental frequency in Hz
    
    %% n: if there is not silent compared to threshold then calc it
    if ~silent && f0 > 0
        v = 69 + 12 *log2(f0/440); % MIDI number(v), digital standard

        % previously val was rounded but note was not, leading octave to be
        % nonrounded while note is rounded
        m = round(v);
        note = mod(m, 12);
        val = round(note);
        octave = floor(m/12)-1; 
        Cents = (v - m) * 100; % how off tune you are
    
        if val == 12 % if we overflow, circle back
            val = 0;
        end
        val = val+1; % matlab array start at 1
        set(Label, 'String', sprintf('Note: %s%d | Cents: %.1f', nodes(val), octave,Cents));

        clearpoints(h); % delete previous point
        addpoints(h,0.5,Cents); % add new point

    else
        % don't do anything if silent
        set(Label, 'String', sprintf('Note: -- | Cents: --'));
        clearpoints(h); % delete previous point
    end

    

    % part below draws plot
    %% ----------------------------------------------------------

    drawnow;






   
  

     % change this delay to whatever our refresh rate is in seconds
    pause(0.8) 
    delete("C:\Users\arina\Desktop\E26\DSP\tuner_fin\samples\sample.wav")
    
end
%if using recalibration function sil file needs to be overwriten aswell
%delete("C:\Users\arina\Desktop\E26\DSP\tuner_fin\sil.wav") 

%   
