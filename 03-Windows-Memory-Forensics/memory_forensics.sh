#!/bin/bash
# Author: Efrat Yifrach
# Description: Automated Windows Memory Forensics & Artifact Carver (Volatility, Binwalk & Bulk Extractor)

#the current location
HOME=$(pwd)
#Applications to install
apps=("binutils" "bulk_extractor" "foremost" "binwalk") 

# Use Volatility to extract more information.
function VOLATILITY() {
    echo
    # Check if Volatility is working; if not, display a message for the user.
    echo "[+] Extracting more information..."
    $HOME/forensic_case/Volatility/vol -f "$file" imageinfo | grep Suggested | awk '{print $4}' | awk -F ',' '{print $1}' >/dev/null 2>&1

    if [ "$?" -ne 0 ]; then
        echo
        echo "[+] Failed to use Volatility."
    else
        echo "[+] Volatility is working, continuing..."

        # Save the profile into a variable for easier use.
        PROFILE=$($HOME/forensic_case/Volatility/vol -f "$file" imageinfo | grep Suggested | awk '{print $4}' | awk -F ',' '{print $1}')

        echo
        # Search for running processes.
        echo "[+] Getting processes list from the memory:"
        $HOME/forensic_case/Volatility/vol -f "$file" --profile=$PROFILE pslist | tee $HOME/forensic_case/processes.txt

        echo
        # Search for network connections.
        echo "[+] Getting information related to network connections..."
        $HOME/forensic_case/Volatility/vol -f "$file" --profile=$PROFILE connscan | tee $HOME/forensic_case/connections_scan.txt 

        echo
        # Search for hive list.
        echo "[+] Providing hive list:"
        $HOME/forensic_case/Volatility/vol -f "$file" --profile=$PROFILE hivelist | tee $HOME/forensic_case/hives.txt 

        echo
        # Attempt to extract registry information; if unsuccessful, display a message and continue.
        # Create a directory for registry information.
        mkdir $HOME/forensic_case/registry_information
        $HOME/forensic_case/Volatility/vol -f "$file" --profile=$PROFILE dumpregistry --dump-dir $HOME/forensic_case/registry_information 

        if [ "$?" -ne 0 ]; then
            echo
            echo "[+] Couldn't extract hive list, continuing..."
        else
            echo
            # Attempt to extract usernames from the SAM file.
            echo "[+] Extracting usernames from the SAM file:"
            $HOME/forensic_case/Volatility/vol -f "$file" --profile=$PROFILE printkey -K "SAM\\Domains\\Account\\Users\\Names" | tee $HOME/forensic_case/SAM_usernames.txt
            
            echo
            # Attempt to extract executable names from the SYSTEM file.
            echo "[+] Finding executable names from the SYSTEM file:"
            $HOME/forensic_case/Volatility/vol -f "$file" --profile=$PROFILE printkey -K "Software\\Microsoft\\Windows\\CurrentVersion\\Run" | tee $HOME/forensic_case/executable.txt
        fi
    fi

    sleep 2
    echo
    # Print the finish part.
    echo "[+] Finishing..."
    echo
    # Print the investigation start and end times.
    echo "Start time: $START"
    echo "End time: $(date)"
    sleep 1 
    echo
    # Print the number of extracted files.
    dir=$(find $HOME/forensic_case -type f | grep -v Volatility | wc -l)
    echo "Number of extracted files: $dir"
    echo
    sleep 1
    #save the names files, the start and end the time into a report file.
    find $HOME/forensic_case -type f | grep -v Volatility >> $HOME/forensic_case/report.txt
    echo >> $HOME/forensic_case/report.txt
    echo $START >> $HOME/forensic_case/report.txt
    echo $(date) >> $HOME/forensic_case/report.txt
    echo "[+] create a report file named report.txt"
    sleep 1
    echo
    # Zip all the extracted files into project.zip Except the Volatility directory.
    echo "[+] Zipping all the files..."
    find ./forensic_case -type f | grep -v Volatility | zip project.zip -@ >/dev/null 2>&1
    echo "[+] All extracted files are in project.zip."
}


#use carvers on the investigate file and saveing the data into text files.
function CARVERS()
{
    echo "[+] Extracting files... this might take a few seconds."
    echo
    sleep 3
    #extract to the relevant folders.
    binwalk $file -o $HOME/forensic_case/binwalk 
    bulk_extractor $file -o $HOME/forensic_case/bulk_extractor 
    foremost $file -o $HOME/forensic_case/foremost
    echo
    sleep 1 
    #searches for a pcap file and shows its details.
    echo "[+] Checking for PCAP file...."
    ls $HOME/forensic_case/bulk_extractor | grep "\.pcap" 
    if [ "$?" == "1" ]; then
        echo "[+] Couldn't find a PCAP file..."
    else
		echo "[+] PCAP file was found!"
		#print pcap location.
		pcap=$( ls $HOME/forensic_case/bulk_extractor | grep "\.pcap" )
        echo "Location: $HOME/forensic_case/bulk_extractor/$pcap"
        #print the pcap size.
        pcap_file=$(ls $HOME/forensic_case/bulk_extractor | grep "\.pcap")
        file_size=$(ls -l $HOME/forensic_case/bulk_extractor/$pcap_file | awk '{print $(NF-4)}')
        echo "File size: $file_size"
    fi
    sleep 1
    echo
    #use Strings on the investigate file and save the result into a text file.
    echo "[+] Extracting human readable strings..."
    strings $file > $HOME/forensic_case/strings.txt 
    echo "[+] Strings saved in $HOME/forensic_case/strings.txt"
    sleep 2
    echo
    #check for exe files.
    echo "[+] Checking if there are exe files..."
    exe_files=$(find "$HOME/forensic_case" -type f -name '*.exe')
    if [ -z "$exe_files" ]; then 
        echo "[+] No .exe files found in the specified directory."
    else
        echo "[+] found some exe files, using text manipulation on them..."
		#use strings on any exe file that has been found, and searching for data like username, password and urls.
		#save the results into the text file.
        for exe_file in $exe_files; do 
			strings $exe_file | grep -i -E 'username|user' >> $HOME/forensic_case/information.txt
			strings $exe_file | grep -i -E 'password|passwords' >> $HOME/forensic_case/information.txt
			strings $exe_file | grep -i -E 'http|https' >> $HOME/forensic_case/information.txt
			
            echo "[+] saveing the strings from $exe_file to information.txt"
            echo
            
        done
    fi
    
    sleep 2
    echo
    #call to the next function.
    VOLATILITY
}

#install Volatility.
function INSTALLVOL()
{
	echo "[+] Installing Volatility..."
	git clone https://github.com/efratyifrach/Volatility.git $HOME/forensic_case/Volatility/
	if [ "$?" == "1" ]
	then
		echo
		echo "[+] Failed to install Volatility!"
	else
		echo
		echo "[+] Volatility has been successfully installed!"
		echo "Location:$HOME/forensic_case/volatility"
	#adds execute permission to the 'vol' file.
	sudo chmod +x $HOME/forensic_case/Volatility/vol
	fi
	
	echo
	sleep 2
	#call the next function.
	CARVERS
}

# Downloads the relevant tools, checking if it exists, if not install it.
function install() {
    for app in "${apps[@]}"; do
        if ! dpkg -s "$app" >/dev/null 2>&1; then 
            echo "[+] $app is not installed, installing..."
            sudo apt install "$app" -y >/dev/null 2>&1
        else
            echo "[+] $app already installed"
        fi
    done
sleep 2
    #call the next function.
    INSTALLVOL  
}
 

#check if you are root, if not, exiting else getting information from the user.
function START()
{
	START=$(date)
	user=$(whoami)

	if [ "$user" == "root" ]
	then
		echo "You are root... continuing..."
	else
		echo "You are not root... exiting..."
		exit
	fi
	sleep 3
	echo
	#get the user information.
	echo "Please enter a full path to the file you would like to investigate:"
	read file
	#Check if the file exists, if not give a second chances.
	if [ -f "$file" ]; then
		echo "[+] The file exists at this specified path, continuing..."
	else
		echo "[+] The file does not exist at this specified path, try again..."
		START
	fi
	sleep 3
	#creat a directories for later use.
	echo "[+] Creating a directory for the case..."
	sleep 3
	mkdir $HOME/forensic_case $HOME/forensic_case/binwalk $HOME/forensic_case/bulk_extractor $HOME/forensic_case/foremost > /dev/null 2>&1
	#call the next function.
	install
}
#titel
figlet Windows Forensics 


sleep 1
#call the first function
START
