%File: STOconverter.m
%Author: Matt Galassi
%Date Created: 2023, July 5
%Last Updated: 2023, July 6

% Instructions:

% Data will be arranged in data_all, ordered by the first number in the 
% IMU File Name. Input segment name into "headers" variable below based 
% on the "IMU Names" format; match the segment name to the order of the 
% IMU data. 

% CSVs will all need to be in the same folder for multi-select to work.

% Input the sampling frequency into "Freq" variable.

% Input desired output file name into "STOname".

%Adjust startIDX if there are more or less rows of NaNs at the start of 
% the data.

% IMU Names:
% "tibia_l_imu", "pelvis_imu","femur_l_imu", "tibia_l_imu","femur_r_imu",
% "calcn_r_imu", "calcn_l_imu", "torso_imu"

% Definitions
% startIDX = start of the index to skip NaNs, Headers, and Zeros
% ii = data set number (in the loop)
% row_num = row number (in the loop)


%%
clear,clc

%Input IMU names
headers = ["time","tibia_r_imu","tibia_l_imu","femur_r_imu","femur_l_imu","pelvis_imu"];

%Input Sampling Frequency
Freq = 60;

%Input STO file Name
STOname = 'CircleJ7_test';

%start index to skip 0's and NaNs
startIDX = 9;

% Create Headers
datatype= "DataType=Quaternion";
ver = "version= 3";
OSver = "OpenSimVersion= 4.1";
endh = "endheader";
FreqH = strcat("DataRate=",string(fix(Freq)));

% Select CSVs
% builds array based on the order of the files within the folder they are
% in. Should be ordered the same based on IMU number
[file_paths,paths] = uigetfile('*.csv', 'Select CSV Files', 'MultiSelect','on');

if ischar(file_paths)
    file_paths = {file_paths};                                              
end

data_all = cell(1,numel(file_paths));

fullpath = cell(1,numel(file_paths));

for ii = 1:numel(file_paths)
    fullpath{ii} = fullfile(paths,file_paths{ii});
end

for ii = 1:numel(file_paths)
    data_all{ii} = readmatrix(fullpath{ii},'NumHeaderLines', 1);
end

% Minimum Rows Among Data Sets, Trim other sets to match
colsz = zeros(1,numel(file_paths));
for ii = 1:numel(file_paths)
    [colsz(ii),n]=size(data_all{ii});
end

colsz = sort(colsz);
colsz = colsz(1,1);

time_vec = zeros(colsz-startIDX+1,1);
time_vec(1,1) = 0;
time_vec(2,1) = 1/Freq;
for ii = 3:(colsz-startIDX+1)
    time_vec(ii,1) = time_vec(ii-1,1)+(1/Freq);
end

% Concat Quaternion Data
new_data = cell(1,numel(file_paths));

for ii = 1:numel(file_paths)
    for row_num = startIDX:colsz
        new_data{ii}(row_num-startIDX+1,1) = strcat(" ",string(data_all{ii}(row_num,3)), ',', " ",string(data_all{ii}(row_num,4)),','," ",string(data_all{ii}(row_num,5)),','," ",string(data_all{ii}(row_num,6)));
    end 
end

outputfile = [STOname '.sto'];
fid = fopen(outputfile, 'w');

% Write the headers and table headers
fprintf(fid,'%s\n%s\n%s\n%s\n%s\n', FreqH,datatype,ver,OSver,endh);
fprintf(fid,'%s\t',headers(1:end-1));
fprintf(fid,'%s\t',headers(end));
fprintf(fid,'\n');

% Write data
quat_data = horzcat(new_data{:,:});
for row_num = 1:(colsz-startIDX)
    fprintf(fid,'%g\t',time_vec(row_num,1));
    fprintf(fid,'%s\t', quat_data(row_num,:));
    fprintf(fid,'\n');
end
 
fclose(fid);
