import { Stat } from "./Stat";
import { formatCurrency } from "../../utils/formatCurrency";

const MS_PER_DAY = 24 * 60 * 60 * 1000;

// Only the nights of a stay that actually fall inside the selected period.
function nightsInsidePeriod(stay, periodStart, periodEnd) {
    const stayStart = new Date(stay.startDate).getTime();
    const stayEnd = new Date(stay.endDate).getTime();

    if (Number.isNaN(stayStart) || Number.isNaN(stayEnd)) return 0;

    const overlapStart = Math.max(stayStart, periodStart.getTime());
    const overlapEnd = Math.min(stayEnd, periodEnd.getTime());

    if (overlapEnd <= overlapStart) return 0;

    return Math.round((overlapEnd - overlapStart) / MS_PER_DAY);
}

export function Stats({
    bookings = [],
    confirmedStays = [],
    numDays,
    cabinCount,
    periodStart,
    periodEnd,
}) {
    const numBookings = bookings.length;

    // Booking value, not money collected: unpaid reservations are included.
    const bookingValue = bookings.reduce(
        (acc, cur) => acc + (Number(cur.totalPrice) || 0),
        0,
    );

    const recentStays = confirmedStays.length;

    const occupiedNights =
        periodStart && periodEnd
            ? confirmedStays.reduce(
                  (acc, stay) =>
                      acc + nightsInsidePeriod(stay, periodStart, periodEnd),
                  0,
              )
            : 0;

    const occupancy =
        numDays > 0 && cabinCount > 0
            ? occupiedNights / (numDays * cabinCount)
            : 0;

    return (
        <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-4">
            <Stat
                title="Bookings"
                value={numBookings}
                icon="📅"
                color="#3b82f6"
            />
            <Stat
                title="Booking value"
                value={formatCurrency(bookingValue)}
                icon="💰"
                color="#10b981"
            />
            <Stat
                title="Recent stays"
                value={recentStays}
                icon="🛎️"
                color="#f59e0b"
            />
            <Stat
                title="Occupancy rate"
                value={`${Math.round(occupancy * 100)}%`}
                icon="📈"
                color="#8b5cf6"
            />
        </div>
    );
}
