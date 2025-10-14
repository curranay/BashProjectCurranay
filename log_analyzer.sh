#!/bin/bash

# log_analyzer.sh

# function to display help topics
usage() {
    cat << EOF
Usage: $0 [OPTIONS] FILE
Analyze log files and extract useful information.

Options:
  -h            Show this help message and exit
  -e PATTERN    Filter lines matching the given regular expression (default: "ERROR|WARN")
  -c            Count the number of matching lines instead of printing them

Arguments:
  FILE          Path to the log file to analyze

Examples:
  $0 -e "ERROR" /var/log/syslog     # Show all ERROR lines
  $0 -c /var/log/syslog             # Count ERROR and WARN lines
EOF
}

# fefault values
pattern="ERROR|WARN"
count_only=false

# parse options
while getopts ":he:c" opt; do
    case ${opt} in
        h )
            usage
            exit 0
            ;;
        e )
            pattern="$OPTARG"
            ;;
        c )
            count_only=true
            ;;
        \? )
            echo "Invalid option: -$OPTARG" >&2
            usage
            exit 1
            ;;
        : )
            echo "Option -$OPTARG requires an argument." >&2
            usage
            exit 1
            ;;
    esac
done
shift $((OPTIND -1))

# check for file argument
if [ $# -lt 1 ]; then
    echo "Error: No log file specified." >&2
    usage
    exit 1
fi

log_file="$1"

# check if file exists and is readable
if [ ! -f "$log_file" ]; then
    echo "Error: File '$log_file' does not exist." >&2
    exit 1
fi

if [ ! -r "$log_file" ]; then
    echo "Error: File '$log_file' is not readable." >&2
    exit 1
fi

# analyze the log file
if [ "$count_only" = true ]; then
    grep -E "$pattern" "$log_file" | wc -l
else
    grep -E "$pattern" "$log_file"
fi
