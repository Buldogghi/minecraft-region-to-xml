# minecraft-region-to-xml

A bash script to convert a minecraft (Java edition) region folder (so the block and entities in a minecraft world) to .xml files and in reverse being able to convert .xml to .mca files.
Under the hood, the script uses mcwutil by @Hawk777.

This script is made to run on Linux and won't work out of the box in windows and support for other unix like operating systems is not tested. If you really need this to work on windows you could try to install "Git for Windows" which includes a bash interpreter, though don't get your expectations up.

To use it:

- Clone this repo (with `git clone https://github.com/Buldogghi/minecraft-region-to-xml.git` or by downloading the code as a .zip file)
- Open a terminal in the same directory as the cloned repo
- Run the script with `./main.sh` with as arguments (the text after the initial command) being the region directory and a target directory to be created by the script.

# Usage (Directly from the script)

```
Usage: ./main.sh [OPTIONS] SOURCE TARGET

Arguments:
  SOURCE
    File or directory to convert

  TARGET
    Output directory where converted files are placed

Options:
  -r
    Revert .xml file to .mca, in this case the SOURCE is the directory with
    all of the .xml files and the TARGET is the world's region file, I heavily
    recommend to backup the world before overwriting its region folder.

  -j <jobs>
    How many parallel jobs to spawn (defaults to the number of processing
    units available)
```
