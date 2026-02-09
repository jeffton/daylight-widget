This is a Garmin widget built for the Instinct 2 (monochrome display, 176x176 pixels). Draw in black and white only.

Do not make null checks for variables that aren't nullable. Don't make arguments and variables nullable unless they must be.

Be careful with number types and note the difference between Number, Numeric and Float. Don't convert unless we have to. Especially note that calling toNumber() on a float floors it, so avoid that.

Always check the Garmin ConnectIQ API docs for involved classes and methods. Sometimes things are surprising.
Docs are located here: /Users/dt/Library/Application Support/Garmin/ConnectIQ/Sdks/connectiq-sdk-mac-8.2.3-2025-08-11-cac5b3b21/doc/

Build command is given below. Build after all changes.

java -Xms1g -Dfile.encoding=UTF-8 -Dapple.awt.UIElement=true -jar /Users/dt/Library/Application Support/Garmin/ConnectIQ/Sdks/connectiq-sdk-mac-8.2.3-2025-08-11-cac5b3b21/bin/monkeybrains.jar -o bin/Daylight.prg -f /Users/dt/Github/daylight-widget/monkey.jungle -y /Users/dt/Library/CloudStorage/OneDrive-Personal/Garmin-dev/developer_key -d instinct2_sim -w

Don't mention the warnings from builds about the glance view and languages - I know and will deal with those later.