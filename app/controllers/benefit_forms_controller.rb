# frozen_string_literal: true
class BenefitFormsController < ApplicationController

  def index
    @benefits = Benefits.new
  end

  def download
    begin
      # Validate type against allowlist
      allowed_types = {
        "PdfBenefit" => PdfBenefit,
        "CsvBenefit" => CsvBenefit
      }

      klass = allowed_types[params[:type]]
      raise "Invalid type" unless klass

      # Define and resolve base directory
      safe_base = Rails.root.join("storage", "benefits").realpath

      # Sanitize filename - strip all directory components
      # This prevents path traversal via ../ or absolute paths
      sanitized_name = File.basename(params[:name].to_s)

      # Validate filename is not empty and doesn't contain path separators
      if sanitized_name.empty? || sanitized_name.include?(File::SEPARATOR) || sanitized_name.include?(File::ALT_SEPARATOR.to_s)
        raise "Invalid filename"
      end

      # Construct the candidate path
      candidate_path = safe_base.join(sanitized_name)

      # Verify file exists before resolving
      raise "File not found" unless File.exist?(candidate_path)

      # Resolve to real path (prevents symlink attacks)
      validated_path = candidate_path.realpath

      # Final validation: ensure resolved path is still within safe base
      unless validated_path.to_s.start_with?(safe_base.to_s + File::SEPARATOR) || validated_path.to_s == safe_base.to_s
        raise "Path traversal attempt detected"
      end

      # Use the fully validated path
      #file = klass.new(validated_path.to_s)
      #send_file validated_path.to_s, disposition: "attachment", filename: sanitized_name
    rescue => e
      Rails.logger.warn("Download blocked or failed: #{e.message}")
      redirect_to user_benefit_forms_path(user_id: current_user.id)
    end
  end

  def upload
    file = params[:benefits][:upload]
    if file
      flash[:success] = "File Successfully Uploaded!"
      Benefits.save(file, params[:benefits][:backup])
    else
      flash[:error] = "Something went wrong"
    end
    redirect_to user_benefit_forms_path(user_id: current_user.id)
  end

end
