/**
 * Helper class for evenly distributing quantities across schedule intervals
 * Based on evenly_distribute_kits-v3.html algorithm
 */
public class ScheduleDistributionUtil {
    
    /**
     * Calculates the distribution of quantities across intervals
     * @param totalQty Total quantity to distribute
     * @param totalIntervals Number of intervals to distribute across
     * @return List of integer quantities for each interval
     */
    public static List<Integer> distributeQuantities(Integer totalQty, Integer totalIntervals) {
        if (totalIntervals <= 0) return new List<Integer>();
        if (totalIntervals == 1) return new List<Integer>{totalQty};
        
        List<Integer> result = new List<Integer>();
        
        // Base quantity per interval (floor division)
        Integer baseQty = totalQty / totalIntervals;
        
        // Remainder to distribute
        Integer remainder = totalQty - (baseQty * totalIntervals);
        
        // Initialize all intervals with base quantity
        for (Integer i = 0; i < totalIntervals; i++) {
            result.add(baseQty);
        }
        
        // Distribute remainder using alternating pattern
        if (remainder > 0) {
            // Calculate the step size for distributing the remainder
            // This creates an alternating pattern starting from the first interval
            Decimal step = (Decimal)totalIntervals / remainder;
            
            for (Integer i = 0; i < remainder; i++) {
                // Calculate index to increment using alternating pattern
                Integer idx = Math.floor(i * step).intValue();
                result[idx] += 1;
            }
        }
        
        return result;
    }
    
    /**
     * Generates a schedule of dates based on starting date, interval, and total count
     * @param startDate The first date in the schedule
     * @param intervalMonths Number of months between each date
     * @param count Total number of dates to generate
     * @return List of dates
     */
    public static List<Date> generateScheduleDates(Date startDate, Integer intervalMonths, Integer count) {
        List<Date> dates = new List<Date>();
        Date currentDate = startDate;
        
        // Add start date
        dates.add(currentDate);
        
        // The first increment should align to the 1st of the next interval month
        // unless the start date is already the 1st
        if (currentDate.day() != 1 && count > 1) {
            // Move to the 1st day of the next interval month
            Integer nextMonth = currentDate.month() + intervalMonths;
            Integer yearAdjustment = (nextMonth - 1) / 12;
            Integer adjustedMonth = Math.mod(nextMonth - 1, 12) + 1;
            
            currentDate = Date.newInstance(
                currentDate.year() + yearAdjustment,
                adjustedMonth,
                1
            );
            
            dates.add(currentDate);
            count--;
        }
        
        // Generate remaining dates
        for (Integer i = 1; i < count; i++) {
            Integer nextMonth = currentDate.month() + intervalMonths;
            Integer yearAdjustment = (nextMonth - 1) / 12;
            Integer adjustedMonth = Math.mod(nextMonth - 1, 12) + 1;
            
            currentDate = Date.newInstance(
                currentDate.year() + yearAdjustment,
                adjustedMonth,
                1
            );
            
            dates.add(currentDate);
        }
        
        return dates;
    }
    
    /**
     * Creates schedule items with evenly distributed quantities
     * @param totalQty Total quantity to distribute
     * @param startDate Starting date
     * @param termMonths Term length in months
     * @param everyNMonths Interval between schedules
     * @return List of ScheduleItems representing the distribution
     */
    public static List<ScheduleItem> createEvenlyDistributedSchedules(
        Integer totalQty, 
        Date startDate, 
        Integer termMonths, 
        Integer everyNMonths
    ) {
        // Calculate total intervals
        Integer totalIntervals = Math.ceil(termMonths / (Decimal)everyNMonths).intValue();
        
        // Get quantity distribution
        List<Integer> quantities = distributeQuantities(totalQty, totalIntervals);
        
        // Generate schedule dates
        List<Date> dates = generateScheduleDates(startDate, everyNMonths, totalIntervals);
        
        // Create schedule items
        List<ScheduleItem> schedules = new List<ScheduleItem>();
        
        for (Integer i = 0; i < totalIntervals; i++) {
            schedules.add(new ScheduleItem(
                dates[i],
                quantities[i],
                i + 1
            ));
        }
        
        return schedules;
    }
    
    /**
     * Inner class to represent a schedule item
     */
    public class ScheduleItem {
        public Date scheduleDate { get; set; }
        public Integer quantity { get; set; }
        public Integer interval { get; set; }
        
        public ScheduleItem(Date dt, Integer qty, Integer intv) {
            this.scheduleDate = dt;
            this.quantity = qty;
            this.interval = intv;
        }
    }
}