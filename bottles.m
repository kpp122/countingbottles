clear all
close all

imagefiles = dir("*.png");
files_len = length(imagefiles);

for ii=1:files_len
    img_name = imagefiles(ii).name;
    save_name = "result_" + ii + ".jpg";
    img = imread(img_name);
    count = findBottles(img, save_name);
    img_name
    disp("Bottles found : " + count)
end


function count = findBottles(img, save_name)
    
    bw = imbinarize(img);
    bw = bwareaopen(bw, 100);
    
    se = strel('disk', 10);
    bw = imclose(bw, se);
    
    img2 = img;
    [centersB, radiiB, metricB] = imfindcircles(bw,[15 25], ObjectPolarity="bright");
    
    ellip = horzcat(centersB, radiiB);
    
    img2 = insertShape(img2, 'FilledCircle', ellip, Color='black', Opacity=1);
    
    [centersC, radiiC, metricC] = imfindcircles(bw,[35 45], ObjectPolarity="bright");
    ellip = horzcat(centersC, radiiC);
    img2 = insertShape(img2, 'FilledCircle', ellip, Color='black', Opacity=1);
    
    bw_1 = imbinarize(rgb2gray(img2), 0.85);

    opened = imclose(bw_1, strel('disk', 25));
    opened = imopen(opened, strel('disk', 9));
    
    %%
    [labeled, numberObjects] = bwlabel(opened);
    st = regionprops(labeled, 'ConvexHull');
    
    %% 
    bottles_count = size(centersB, 1) + size(centersC, 1)
    objects = numberObjects;
    txt = ["Bottles : " + bottles_count "Something else : " + objects];
    position = [10 10; 10 50];
    txt_color = {"green", "red"};
    j = insertText(img, position, txt, textColor=txt_color, FontSize=20, BoxOpacity=0);
    
    figure; imshow(j);
    viscircles(centersB, radiiB,'EdgeColor','g');
    viscircles(centersC, radiiC,'EdgeColor','g');

    if objects > 0
        for ii=1:length(st)
            convex = st(ii).ConvexHull;
            hold on
            plot(convex(:,1),convex(:,2), Color='red', LineWidth=2);
        end
    end
    saveas(gcf, save_name);

    count = bottles_count
end