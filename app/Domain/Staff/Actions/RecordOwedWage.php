<?php

namespace App\Domain\Staff\Actions;

use App\Domain\Platform\Audit\AuditTrail;
use App\Domain\Staff\Models\OwedWage;
use App\Domain\Staff\Models\PayrollRun;
use App\Models\User;
use Carbon\CarbonImmutable;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

/**
 * Records a day's wage a staff member earned, to be paid with the month's payroll. A month already paid is
 * closed, so its wages can no longer change.
 */
class RecordOwedWage
{
    public function __construct(private AuditTrail $auditTrail) {}

    /**
     * @param  array{amount: int, spent_on?: ?string}  $data
     *
     * @throws ValidationException
     */
    public function handle(User $actor, User $employee, array $data): OwedWage
    {
        $workedOn = CarbonImmutable::parse($data['spent_on'] ?? now($actor->tenant->timezone)->toDateString());

        return DB::transaction(function () use ($actor, $employee, $data, $workedOn): OwedWage {
            self::ensureMonthOpen($workedOn);

            $wage = new OwedWage(['user_id' => $employee->id, 'worked_on' => $workedOn->toDateString(), 'amount' => $data['amount']]);
            $wage->forceFill(['recorded_by' => $actor->id])->save();

            $this->auditTrail->record('employee.daily_wage_owed', $wage, $actor, 'Daily wage owed', [
                'employee_id' => $employee->id,
                'amount' => $wage->amount,
                'worked_on' => $wage->worked_on->toDateString(),
            ]);

            return $wage;
        });
    }

    /**
     * @throws ValidationException when the month of [$day] has been paid
     */
    public static function ensureMonthOpen(CarbonImmutable $day): void
    {
        $paid = PayrollRun::query()
            ->where('year', $day->year)
            ->where('month', $day->month)
            ->where('status', 'paid')
            ->exists();

        if ($paid) {
            throw ValidationException::withMessages(['spent_on' => __('This month has been paid and can no longer change.')]);
        }
    }
}
