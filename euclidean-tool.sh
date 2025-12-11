#!/bin/bash
MAX_VERTICES=6
SCALE=5
VERTEX_COUNT=0
CENTER_X=0
CENTER_Y=0
declare -a VERTICES_ABS
function set_center() {

read -p "Enter the new center X coordinate (e.g., 5): " new_cx
read -p "Enter the new center Y coordinate (e.g., 10): " new_cy
if [[ $new_cx =~ ^-?[0-9]+$ ]] && [[ $new_cy =~ ^-?[0-9]+$ ]]; then
	CENTER_X=$new_cx
	CENTER_Y=$new_cy
echo "CENTER point to set to:($CENTER_X,$CENTER_Y)"
else
	echo "Error: Invalid coordinate format, Please enter integer numbers."
fi
}
function add_vertices() {
	if [ $VERTEX_COUNT -ge $MAX_VERTICES ]; then
		echo "MAXIMUM vertex count ($MAX_VERTICES) reached."
		return
	fi
	echo " "
	echo "-----Vertex $(VERTEX_COUNT + 1)) Input...."
	echo "Current Center:($CENTER_X,$CENTER_Y)"
	echo "Choose input mode:"
	echo "1)Absolute Coordinates (e.g., 12 8)"
	echo "2)Relative Offset (e.g., 2 -3 to center)"
	read -p "Enter choice (1/2): " mode
	case $mode in
		1)
		   read p "Enter ABSOLUTE X Y coordinates: " input
		   if [[ $input =~ ^-?[0-9-]+(\.[0-9]+)?[[:space:]]+?[0-9-]+(\.[0-9]+)$ ]]; then
	      read ABS_X ABS_Y <<< "$input"
	      RELATIVE_X=$(echo "scale=$SCALE; $ABS_X - $CENTER_X" | bc)
	      RELATIVE_Y=$(echo "scale=$SCALE; $ABS_Y - $CENTER_Y" | bc)
        echo "->Absolute:($ABS_X $ABS_Y).Relative:($RELATIVE_X, $RELATIVE_Y)"
else

        echo "Error:Invalid input format. Please enter two numbers (xy) seperated by a space."
	return
	      fi
	      ;;
      2)
	      read -p "Enter RELATIVE OFFSET X Y coordinates: " input
	      if [[ $input =~ ^-?[0-9]+(\.[0-9]+)?[[:space:]]+?[0-9]+(\.[0-9]+)?$ ]]; then
		      read RELATIVE_X RELATIVE_Y <<< "$input"
		      ABS_X=$(echo "scale=$SCALE; $CENTER_X + $RELATIVE_X" | bc)
		      ABS_Y=$(echo "scale=$SCALE; $CENTER_Y + $RELATIVE_Y" | bc)
		      echo "->Relative: ($RELATIVE_X; $RELATIVE_Y)Absolute:($ABS_X,$ABS_Y)"
	      else
		      echo "Error: Invalid input format. Please entertwo numbers (xy) seperated by
		      a space."
		      return
	      fi
	      ;;
      *)
	      echo "Error:Invalid."
	      return
	      ;;
esac
VERTICES_ABS[$VERTEX_COUNT]="$ABS_X $ABS_Y"
VERTEX_COUNT=$((VERTEX_COUNT + 1))
echo "Vertex $((VERTEX_COUNT)) added successfully."
}
function display_status() {
	echo " "
	echo"----STATUS----"
	echo "Center Point:($CENTER_X, $CENTER_Y)"
	echo "VERTICES Added:$VERTEX_COUNT/$MAX_VERTICES"
	if [ $VERTEX_COUNT -gt 0 ]; then
		echo "VERTICES (Absolute):"
		for i in "${!VERTICES_ABS[@]}"; do
			echo " V$((i + 2))${VERTICES_ABS[i]}"
		done
	fi
}
function run_calculations() {
	if [ $VERTEX_COUNT -lt 3 ]; then
		echo "Need at least 3 Vertices to form a polygon for meaningful calculations."
		return
	fi
	echo " "
	echo "Euclidean Calculations (bc, scale=$SCALE)---"
	first_vertex_x=$(echo "${VERTICES_ABS[0]}" | awk '{print $1}')
	first_vertex_y=$(echo "${VERTICES_ABS[0]}" | awk '{print $2}')
	DISTANCE_SQ=$(echo "scale=$SCALE:\
		($first_vertex_x - $CENTER_X)^2 + ($first_vertex_y - $CENTER_Y)^2" | bc)
	DISTANCE=$(echo "scale=$SCALE; sqrt ($DISTANCE_SQ)" | bc)
	echo "Distance of V1 ($first_vertex_x, $first_vertex_y) from center:"
	echo "-> Eulidean Distance: $DISTANCE"
}
echo "==================================================================================="
echo "               EUCLIDEAN POLYGON (MAX $MAX_VERTICES TOOL------"
echo "==================================================================================="
set_center
while true; do
	echo " "
	echo "---Menu--"
	echo "1) Add Vertex (Current: $Vertex_COUNT/$MAX_VERTICES)"
	echo "2) Set Center Point"
	echo "3) Show Status and Vertices"
	echo "4) Run Calculations (pipe to bc, scale=$SCALE)"
	echo "5) Exit"
	read -p "Enter choice: " main_choice
	case $main_choice in
		1)
			add_vertex
			;;
		2)
			set_center
			;;
		3)
			display_status
			;;
		4)
			run_calculations
			;;
		5)
			echo "Exiting tool. Final $VERTEX_COUNT vertices recorded."
			exit 0
			;;
	esac
done

