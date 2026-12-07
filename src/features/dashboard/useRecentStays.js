import { useQuery } from "@tanstack/react-query";
import { useSearchParams } from "react-router-dom";
import { getStaysInPeriod } from "../../services/apiBookings";

export function useRecentStays() {
    const [searchParams] = useSearchParams();
    const raw = Number(searchParams.get("last"));
    const numDays = [7, 30, 90].includes(raw) ? raw : 7;

    const {
        data,
        isPending,
        error,
    } = useQuery({
        queryKey: ["stays", numDays],
        queryFn: async () => {
            const periodEnd = new Date();
            periodEnd.setHours(23, 59, 59, 999);

            const periodStart = new Date(periodEnd);
            periodStart.setHours(0, 0, 0, 0);
            periodStart.setDate(periodStart.getDate() - (numDays - 1));

            const stays = await getStaysInPeriod(
                periodStart.toISOString(),
                periodEnd.toISOString(),
            );

            return { stays, periodStart, periodEnd };
        },
    });

    const stays = data?.stays ?? [];
    const confirmedStays = stays.filter(
        (stay) => stay.status === "checked-in" || stay.status === "checked-out",
    );

    return {
        stays,
        confirmedStays,
        isPending,
        error,
        numDays,
        periodStart: data?.periodStart,
        periodEnd: data?.periodEnd,
    };
}
