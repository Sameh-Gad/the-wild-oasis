import { useState } from "react";
import Button from "../../ui/Button";
import FormRow from "../../ui/FormRow";
import Input from "../../ui/Input";
import { useLogin } from "./useLogin";

export const DEMO_EMAIL = "sameh@oasis.com";
export const DEMO_PASSWORD = "12345678";

export function LoginForm() {
    const [email, setEmail] = useState(DEMO_EMAIL);
    const [password, setPassword] = useState(DEMO_PASSWORD);
    const { loginUser, isLoggingIn } = useLogin();

    function handleSubmit(e) {
        e.preventDefault();
        loginUser({ email, password }, { onSettled: () => setPassword("") });
    }

    function handleDemoLogin() {
        setEmail(DEMO_EMAIL);
        setPassword(DEMO_PASSWORD);
        loginUser(
            { email: DEMO_EMAIL, password: DEMO_PASSWORD },
            { onSettled: () => setPassword("") },
        );
    }

    return (
        <form onSubmit={handleSubmit} className="space-y-5">
            <FormRow label="Email address" id="email">
                <Input
                    type="email"
                    id="email"
                    autoComplete="username"
                    placeholder="employee@oasis.com"
                    required
                    value={email}
                    onChange={(e) => setEmail(e.target.value)}
                    disabled={isLoggingIn}
                />
            </FormRow>

            <FormRow label="Password" id="password">
                <Input
                    type="password"
                    id="password"
                    autoComplete="current-password"
                    placeholder="Enter your password"
                    required
                    value={password}
                    onChange={(e) => setPassword(e.target.value)}
                    disabled={isLoggingIn}
                />
            </FormRow>
            <Button
                type="submit"
                disabled={isLoggingIn}
                variation="primary"
                className="w-full"
            >
                {isLoggingIn ? "Logging in..." : "Login"}
            </Button>

            <div className="relative py-1">
                <div className="absolute inset-0 flex items-center">
                    <span className="w-full border-t border-stone-200" />
                </div>
                <div className="relative flex justify-center">
                    <span className="bg-white px-3 text-xs font-medium tracking-wide text-stone-400 uppercase">
                        or
                    </span>
                </div>
            </div>

            <Button
                type="button"
                variation="secondary"
                disabled={isLoggingIn}
                onClick={handleDemoLogin}
                className="w-full"
            >
                Login as Demo Manager
            </Button>

            <p className="text-center text-xs leading-5 text-stone-500">
                Demo only: this dashboard shares its database with the guest
                demo. Do not enter real personal data, and treat anything you
                see here as sample data.
            </p>
        </form>
    );
}
