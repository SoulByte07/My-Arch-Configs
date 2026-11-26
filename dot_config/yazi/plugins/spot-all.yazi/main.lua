local M = {}

function M:spot(job)
	local file = job.file
	local cha = file.cha
	local url = tostring(file.url)
	local rows = {}

	local function add_section(title)
		if #rows > 0 then
			rows[#rows + 1] = ui.Row {}
		end
		rows[#rows + 1] = ui.Row({ title }):style(ui.Style():fg("green"):bold())
	end

	local function add_row(k, v)
		rows[#rows + 1] = ui.Row { "  " .. k .. ":", tostring(v or "-") }
	end

	-- 1. General & Filesystem
	add_section("General")
	add_row("Name", file.name)
	add_row("Path", ya.readable_path(url))
	if file.link_to then
		add_row("Symlink To", tostring(file.link_to))
	end
	add_row("Size", string.format("%s (%s bytes)", ya.readable_size(cha.len), cha.len))

	-- 2. Permissions & Ownership
	add_section("Permissions & Ownership")
	local mode_octal = string.format("%o", cha.mode % 512)
	add_row("Mode", string.format("%s (0%s)", ya.file_perm and ya.file_perm(cha.mode) or "-", mode_octal))
	if cha.uid and cha.gid then
		add_row("Owner / Group", string.format("UID: %d / GID: %d", cha.uid, cha.gid))
	end
	if cha.nlink then
		add_row("Hard Links", tostring(cha.nlink))
	end

	-- 3. Timestamps
	add_section("Timestamps")
	if cha.btime then
		add_row("Created", os.date("%Y-%m-%d %H:%M:%S", math.floor(cha.btime)))
	end
	if cha.mtime then
		add_row("Modified", os.date("%Y-%m-%d %H:%M:%S", math.floor(cha.mtime)))
	end
	if cha.atime then
		add_row("Accessed", os.date("%Y-%m-%d %H:%M:%S", math.floor(cha.atime)))
	end

	-- 4. Deep Inspection
	if cha.is_dir then
		add_section("Directory Details")
		local handle = fs.read_dir(file.url, { limit = 1000 })
		if handle then
			local count_f, count_d = 0, 0
			for _, item in ipairs(handle) do
				if item.cha.is_dir then
					count_d = count_d + 1
				else
					count_f = count_f + 1
				end
			end
			add_row("Contains", string.format("%d files, %d folders", count_f, count_d))
		end
	else
		add_section("File Details")
		add_row("Detected MIME", job.mime)

		local output = Command("file"):arg("-b"):arg(url):output()
		if output and output.status.success then
			local desc = output.stdout:gsub("\n$", "")
			add_row("File Type", desc)
		end

		if job.mime:find("^video/") or job.mime:find("^audio/") or job.mime:find("^image/") then
			local ff_out = Command("ffprobe")
				:arg({
					"-v",
					"quiet",
					"-print_format",
					"json",
					"-show_format",
					"-show_streams",
					url,
				})
				:output()
			if ff_out and ff_out.status.success then
				local ok, data = pcall(ya.json_decode, ff_out.stdout)
				if ok and data then
					add_section("Media Stream Info")
					if data.format then
						if data.format.duration then
							local dur = tonumber(data.format.duration) or 0
							add_row(
								"Duration",
								string.format("%d:%02d (%ss)", math.floor(dur / 60), math.floor(dur % 60), string.format("%.2f", dur))
							)
						end
						if data.format.bit_rate then
							add_row("Bitrate", string.format("%s kbps", math.floor(tonumber(data.format.bit_rate) / 1000)))
						end
					end
					if data.streams then
						for _, stream in ipairs(data.streams) do
							if stream.codec_type == "video" then
								add_row(
									"Video Stream",
									string.format("%s %dx%d (codec: %s)", stream.codec_type, stream.width or 0, stream.height or 0, stream.codec_name or "-")
								)
							elseif stream.codec_type == "audio" then
								add_row(
									"Audio Stream",
									string.format("%s (codec: %s, %s Hz, %d ch)", stream.codec_type, stream.codec_name or "-", stream.sample_rate or "-", stream.channels or 0)
								)
							end
						end
					end
				end
			end
		end

		if job.mime:find("^text/") or job.mime == "application/json" or job.mime == "application/javascript" or job.mime == "application/toml" then
			local wc_out = Command("wc"):arg({ "-l", "-w", "-m", url }):output()
			if wc_out and wc_out.status.success then
				local l, w, c = wc_out.stdout:match("(%d+)%s+(%d+)%s+(%d+)")
				if l then
					add_section("Text Metrics")
					add_row("Lines", l)
					add_row("Words", w)
					add_row("Characters", c)
				end
			end
		end
	end

	ya.spot_table(
		job,
		ui.Table(rows)
			:area(ui.Pos { "center", w = 70, h = 25 })
			:row(job.skip)
			:col(1)
			:col_style(th.spot.tbl_col)
			:cell_style(th.spot.tbl_cell)
			:widths { ui.Constraint.Length(18), ui.Constraint.Fill(1) }
	)
end

return M
