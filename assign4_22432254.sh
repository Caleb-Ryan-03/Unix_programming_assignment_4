#Caleb Ryan, 22432254, calebryan@ucdconnect.ie
#the following is a bash script which takes in 1 input of I or NI and returns a transcript for a B.Sc in computer science
#the grades are selected at random with a function
#theres a fucntion to get gradepoint from the grade
#thres a function to proccess the output for a stage based on given <module code> <credits> <module grade> <grade point>
# the for stages are printed after a header






# if inputs are incorrect or help than the preset message is printed
if [[ $# -ne 1 ]] || [[ "$1" != "I" && "$1" != "NI" ]] || [[ "$1" == "--help" ]]; then
  echo "Correct usage: bsctranscript.sh <I|NI>"
  echo "I for internship in stage 3"
  echo "NI for no internship in stage 3"
  exit 1
fi


# assigns value to variable internship
internship=$1



#loading the data files
source ./stage1.sh.inc
source ./stage2.sh.inc
source ./stage3.sh.inc
source ./stage4.sh.inc
source ./grades.sh.inc
source ./mincredits.sh.inc





#functions to get a random grade
RandomGrade() {
  #number of grades is half of the grades array
  local GradeNumber=$(( ${#grades[@]} / 2 ))
  #finds a random number from 1 to number of grades
  local GradeIndex=$(( RANDOM % GradeNumber ))
  #gets actual index of grade
  GradeIndex=$(( GradeIndex * 2 ))   
  #echos the grade 
  echo "${grades[$GradeIndex]}"
}



# a function that when called gets the grade point from the grade
get_gp() {
    #search grade is input argument
  local search_grade=$1
  #the for loop searches through grades (every other term in grades)
  for ((i=0; i<${#grades[@]}; i+=2)); do
    #if the current grade in for loop is equal to search grade
    if [[ "${grades[$i]}" == "$search_grade" ]]; then
        #the grade point ascociated with current grade is printed
      echo "${grades[$((i+1))]}"
      return
    fi
  done
  #0 is returned if nothing found
  echo 0   
}


process_stage() {
    #the first two arguments of the function are the stage name and the minimum credits
  local stage_name=$1
  local min_credits=$2
  #removes the first two arguments from input as they are already saved
  shift 2
  #an array of core modules is created
  local core_modules=("${!1}")
  shift
  #an array of electvies are created
  local elective_modules=("${!1}")
  #initializes variabes for total gp and credits for the stage
  local stage_total_gp=0
  local stage_credits=0

  #prints the variable stage name 
  echo "$stage_name"

  #the core modules has 3 elements per module which are stored
  for ((i=0; i<${#core_modules[@]}; i+=3)); do
    module_code=${core_modules[$i]}
    module_name=${core_modules[$((i+1))]}
    credits=${core_modules[$((i+2))]}

    #gets grade and grade point
    grade=$(RandomGrade)
    grade_point=$(get_gp $grade)

    # calculates gp and credits
    stage_total_gp=$(( stage_total_gp + grade_point * credits ))
    stage_credits=$(( stage_credits + credits ))

    #prints data
    printf "%-10s %-55s %-4s %-5s %-3s\n" "$module_code" "$module_name" "$credits" "$grade" "$grade_point"
  done

  #create a copy of elective modules so that we can avoid repeating elecs
  temp=("${elective_modules[@]}")
    
    #while there a electives available and not enough credits
  while [[ $"stage_credits" -lt $"minc" && ${#temp[@]} -gt 0 ]]; do
    
    #finds random index for electives
    idx=$(( (RANDOM / 3) % (${#temp[@]} / 3) ))  # Select random module (by group of 3)
    idx=$(( idx * 3 ))

    #extracts module info
    module_code=${temp[$idx]}
    module_name=${temp[$((idx+1))]}
    credits=${temp[$((idx+2))]}

    #clear temp array
    unset 'temp[idx]'
    unset 'temp[idx+1]'
    unset 'temp[idx+2]'
    temp=("${temp[@]}")  

    #same code as for core modules 
    grade=$(RandomGrade)
    grade_point=$(get_gp $grade)

    stage_total_gp=$(( stage_total_gp + grade_point * credits ))
    stage_credits=$(( stage_credits + credits ))

    printf "%-10s %-55s %-4s %-5s %-3s\n" "$module_code" "$module_name" "$credits" "$grade" "$grade_point"
  done
    #finds total gp of the stage
  grand_total_gp=$(( grand_total_gp + stage_total_gp ))
}




#prints header
printf "%-10s %-55s %-5s %-5s %-3s\n" "Module" "Title" "Cred" "Grade" "G.P"
printf "%-10s %-55s %-5s %-5s %-3s\n" "---------" "-------------------------------------------------" "----" "-----" "---"



#initializes gp value
grand_total_gp=0


#processes stages 1 and 2
process_stage "Stage 1" "${mincredits[0]}" "stage1core[@]" "stage1elective[@]"
process_stage "Stage 2" "${mincredits[1]}" "stage2core[@]" "stage2elective[@]"




#in the case of internship the valeus for intership module is added to stage 3
if [[ "$internship" == "I" ]]; then
 
  stage3core+=(COMP30790 "Industry Internship" 15)
fi

#processes stages 3 and 4
process_stage "Stage 3" "${mincredits[2]}" "stage3core[@]" "stage3elective[@]"
process_stage "Stage 4" "${mincredits[3]}" "stage4core[@]" "stage4elective[@]"


#prints total gp
echo "Total grade point score = $grand_total_gp"
