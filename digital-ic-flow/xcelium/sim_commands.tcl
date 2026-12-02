database -open waves -shm -into waves.shm
probe -create counter_tb -depth all -all -database waves

run
