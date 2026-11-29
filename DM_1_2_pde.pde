import processing.video.*;

Capture cam;
color targetColor = color(0,0,0,0); //alpha set to 0
color keyboardColor = color(0,255,0);

void setup() {
  size(640, 480);

  String[] cameras = Capture.list();
  
  if (cameras.length == 0) {
    println("There are no cameras available for capture.");
    exit();
  } else {
    println("Available cameras:");
    for (int i = 0; i < cameras.length; i++) {
      println(cameras[i]);
    }
    
    // The camera can be initialized directly using an 
    // element from the array returned by list():
    cam = new Capture(this, cameras[0]);
    cam.start();     
  }      
}

void draw() {
  if (cam.available() == true) {
    cam.read(); //reads new pixels every frame
  }

  pushMatrix();//preserve current sketch state
  scale(-1,1); //scale -1 on x to flip scene, offsets scene
  translate(-width,0); //move scene back the entire width

  noStroke();
  //sample every fifth pixel
  int stepSize = 5;
  int numTargets = 0; //count how many pixels are target color
  //color targetColor = color(0,0,255);
  int threshold = 150;
  int xSum = 0;
  int ySum = 0;
  if(alpha(targetColor) == 0){
    image(cam,0,0,width,height);
  } else {
    background(0);
  }

  for(int y = 0; y<cam.height; y+=stepSize){
    for(int x = 0; x<cam.width; x+=stepSize){
      float redV = red(cam.pixels[(y*cam.width)+x]);
      float greenV = green(cam.pixels[(y*cam.width)+x]);
      float blueV = blue(cam.pixels[(y*cam.width)+x]);

      //map video x to screen x and make new x,y for the circle
      float cx = map(x, 0, cam.width, 0, width);
      float cy = map(y, 0, cam.height, 0, height);
      //ratio of two sizes times number of spaces skipped
      float cr = width/cam.width * stepSize;
      //circle(cx,cy,cr); //draw circle with that color of size 1

      //if they clicked and no color has been set
      if(mousePressed && alpha(targetColor) == 0) {
        //flip mouseX because scale above does not apply to mouse coordinates
        float mx = map(mouseX, 0, width, width, 0);
        float mouseDist = dist(mx, mouseY, cx, cy);
        if(mouseDist < cr){ //I am on the circle I am inside of
          // set this color to track
          targetColor = color(redV, greenV, blueV);
        }
      } else if(alpha(targetColor) != 0){
        float redTarg = red(targetColor);
        float greenTarg = green(targetColor);
        float blueTarg = blue(targetColor);

        float colorDist = dist(redV, greenV, blueV, redTarg, greenTarg, blueTarg);
        if(colorDist < threshold){
          //if color is close then add mapped x and y to sum
          xSum += cx;
          ySum += cy;
          numTargets++; //increase count so we can do an average
        } //end if(colorDist < threshold){
      }// end else if
    }//end for
  } // end for

  if(numTargets > 10){
    fill(keyboardColor); // draw a bright green circle at average position
    circle(xSum/numTargets, ySum/numTargets, width/cam.width * stepSize);
  }

  popMatrix();
}

void keyPressed() { //anytime a key is pressed
  if (key == 'r') { //if the key is r turn red
    keyboardColor = color(255,0,0);
  } else if (key == 'g') { // green
    keyboardColor = color(0,255,0);
  } else if (key == 'b') { // or blue
    keyboardColor = color(0,0,255);
  } else if (key == 'R') {
    targetColor = color(0,0,0,0);
  }
}
