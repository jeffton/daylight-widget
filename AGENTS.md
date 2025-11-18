This is a Garmin Widget built for the Instinct 2 (monochrome display, 179x179 pixels).

Generally do not be overly cautious in checking input values, ie. don't make null checks for fields that aren't nullable.

Build command is given below. Build after all changes.

java -Xms1g -Dfile.encoding=UTF-8 -Dapple.awt.UIElement=true -jar /Users/dt/Library/Application Support/Garmin/ConnectIQ/Sdks/connectiq-sdk-mac-8.2.3-2025-08-11-cac5b3b21/bin/monkeybrains.jar -o bin/YearWidget.prg -f /Users/dt/Github/YearWidget/monkey.jungle -y /Users/dt/Library/CloudStorage/OneDrive-Personal/Garmin-dev/developer_key -d instinct2_sim -w