#!/bin/bash
# Author: Efrat Yifrach
# Description: Remote Anonymous Reconnaissance Automation via SSH and Nipe (Tor)


#the current location
cpath=$(pwd)




#function to create a log and audit data collecting
function LOG_RESULTS()
{
    echo "[*] Creating audit log..."
    TIME=$(date)
    #adding the date to the audit_log file
    echo "Audit Log - $TIME" >> audit_log.log

    #adding public IP, country and uptime information
    echo "[+] Public IP of the remote machine: $spoofingIP" >> audit_log.log
    echo "[+] Country of the public IP: $country" >> audit_log.log
    echo "[+] Uptime of the remote machine: $uptime" >> audit_log.log

    echo >> audit_log.log #blank line for readability

    #adding Whois results
    echo "[+] Whois result:" >> audit_log.log
    cat $cpath/Remote_Control/whois.txt >> audit_log.log

    echo >> audit_log.log #blank line for readability

    #adding Nmap results
    echo "[+] Nmap result:" >> audit_log.log
    cat $cpath/Remote_Control/nmap.txt >> audit_log.log

    echo >> audit_log.log #blank line for readability

    echo "[+] Audit log successfully created in audit_log.log"
}


#Executes commands on the remote server using sshpss
function REMOTE_COMMANDS()
{
	#Creates a folder named "Remote_Control" on the remote computer
	echo "[*] Creating Remote_Control directory on the remote server..."
	sshpass -p "$password" ssh -o StrictHostKeyChecking=no "$username"@"$ip" "mkdir /home/$username/Desktop/Remote_Control" > /dev/null 2>&1
	echo
	
	#Transfers the second bash file from the local computer to the remote computer
	sshpass -p "$password" scp "$cpath/second_script.sh" "$username@$ip:/home/$username/Desktop/Remote_Control" > /dev/null 2>&1
	echo
	
	#Runs the second bash file on the remote computer
	sshpass -p "$password" ssh -o StrictHostKeyChecking=no "$username@$ip" "echo '$password' | sudo -S bash -c 'echo; bash /home/$username/Desktop/Remote_Control/second_script.sh'" 
	
	#get the public IP.
	spoofingIP=$(sshpass -p "$password" ssh -o StrictHostKeyChecking=no "$username"@"$ip" "curl -s http://icanhazip.com") > /dev/null 2>&1
	#get the uptime.
	uptime=$(sshpass -p "$password" ssh -o StrictHostKeyChecking=no "$username"@"$ip" "echo '$password' | sudo -S uptime") > /dev/null 2>&1
	#get the country name.
	country=$(geoiplookup $spoofingIP | awk '{print $5}') > /dev/null 2>&1
	
	#print the IP+Country+time
	echo
	echo "[*] The public ip of the remote machine is $spoofingIP"
	echo
	sleep 1
    echo "[*] The The uptime of the remote machine is $uptime"
    echo
    sleep 1
    echo "[*] The country of the public ip is $country"
    echo
    sleep 1
    

	#checking the whois and sacn the given address + saveing the results to files
	echo "[*] Using Whois on the given address..."
	sshpass -p "$password" ssh -o StrictHostKeyChecking=no "$username@$ip" "whois $scanIP > /home/$username/Desktop/Remote_Control/whois.txt"
	sleep 1
	echo "[+] The result of whois was saved in /home/$username/Desktop/Remote_Control/whois.txt"
	echo
	echo "[*] Scaning for open ports on the given address..."
	sshpass -p "$password" ssh -o StrictHostKeyChecking=no "$username@$ip" "nmap -p- -sV $scanIP > /home/$username/Desktop/Remote_Control/nmap.txt"
	sleep 1
	echo "[*] The result of the scan was saved in /home/$username/Desktop/Remote_Control/nmap.txt"
	echo
	
	  
	
	#Copy the files to the local computer and deleting from the remote server. 
	sleep 2 
	echo "[*] Copy the Remote_Control directory from the remote server to the local computer..."
	sshpass -p "$password" scp -r "$username@$ip":/home/"$username"/Desktop/Remote_Control $cpath
	echo
	echo "[*] Deleting evidence from the remote computer..."
	sshpass -p "$password" ssh -o StrictHostKeyChecking=no "$username@$ip" "rm -rf /home/$username/Desktop/Remote_Control"
	echo
	sleep 2
	#call the next function
    LOG_RESULTS 
    

	}



# Get user input
function START()
{
	echo
	echo "[*] Please provide the IP address of the remote server:"
	read ip
	echo
	echo "[*] Please provide the user name for the SSH service on the remote server:"
	read username
	echo
	echo "[*] Please provide the password for the SSH service on the remote server:"
	read -s password
	echo
	echo "[*] Please provide the IP address to scan via remote server"
	read scanIP
	echo
	#call the next function
	REMOTE_COMMANDS	
	
}


#Checking if you are root
function I_AM_ROOT()
{
WHOAMI=$(whoami)

if [ "$WHOAMI" != "root" ]; 
	then
    echo "[*] This script must run as root! Exiting..."
    exit
else
    echo "[*] You are root. Continuing..."
    sleep 1
    #call the next function
    START
fi
}



# titel
figlet NETWORK RESEARCH 
sleep 1
echo "[*] Please note that this script must run as Root"
echo
#call the next function
I_AM_ROOT


