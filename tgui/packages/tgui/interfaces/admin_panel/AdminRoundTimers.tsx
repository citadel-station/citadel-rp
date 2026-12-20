import { Box, Button, LabeledList, NoticeBox, Section } from "tgui-core/components";
import { BooleanLike } from "tgui-core/react";

import { useBackend } from "../../backend";
import { Window } from "../../layouts";

interface AdminRoundTimersData {
  roundStarted: BooleanLike;
  voteBeforeEnd: BooleanLike;
  votePaused: BooleanLike;
  secondsToVote: number;
  secondsToEnd: number;
}

const EXTEND_OPTIONS = [5, 10, 60];

const formatMinutes = (seconds: number) => `${Math.floor(seconds / 60)}m ${seconds % 60}s`;

const formatHours = (seconds: number) => {
  const hours = Math.floor(seconds / 3600);
  return `${hours ? `${hours}h ` : ""}${formatMinutes(seconds % 3600)}`;
};

const voteStatus = (data: AdminRoundTimersData) => {
  if (data.votePaused) {
    return `Paused (${formatMinutes(data.secondsToVote)} left)`;
  }
  return data.voteBeforeEnd ? `in ${formatMinutes(data.secondsToVote)}` : "None before hard end";
};

export const AdminRoundTimers = () => {
  const { act, data } = useBackend<AdminRoundTimersData>();
  return (
    <Window width={380} height={270} title="Round Timers">
      <Window.Content scrollable>
        {!data.roundStarted && (
          <NoticeBox>The round has not started; timers are not running yet.</NoticeBox>
        )}
        <Section title="Timers">
          <LabeledList>
            <LabeledList.Item label="Next extension vote">
              {voteStatus(data)}
            </LabeledList.Item>
            <LabeledList.Item label="Extension vote">
              <Button icon="pause" disabled={!!data.votePaused} onClick={() => act("pauseVote")}>
                Pause vote
              </Button>
              <Button icon="play" disabled={!data.votePaused} onClick={() => act("resumeVote")}>
                Resume vote
              </Button>
            </LabeledList.Item>
            <LabeledList.Item label="Hard round end">
              in {formatHours(data.secondsToEnd)}
              <Box color="label" italic>
                The shuttle is called 1 minute before this.
              </Box>
            </LabeledList.Item>
            <LabeledList.Item label="Extend hard end">
              {EXTEND_OPTIONS.map((minutes) => (
                <Button key={minutes} icon="plus" onClick={() => act("extend", { minutes })}>
                  {minutes} min
                </Button>
              ))}
            </LabeledList.Item>
          </LabeledList>
        </Section>
      </Window.Content>
    </Window>
  );
};
