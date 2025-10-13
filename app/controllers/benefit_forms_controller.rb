# frozen_string_literal: true
class BenefitFormsController < ApplicationController

  def index
    @benefits = Benefits.new
  end

  def download
    begin
      path = params[:name]

      allowed_types = {
        "PdfBenefit" => PdfBenefit,
        "CsvBenefit" => CsvBenefit
      }

      klass = allowed_types[params[:type]]
      raise ActionController::BadRequest, "Invalid type" unless klass

      # Define your base directory where files are expected
      safe_base = Rails.root.join("storage", "benefits").realpath

      # Expand and resolve the requested path relative to safe_base
      requested_path = safe_base.join(path).cleanpath

      # Check that the resolved path is still inside the safe base directory
      unless requested_path.to_s.start_with?(safe_base.to_s)
        raise ActionController::BadRequest, "Invalid file path"
      end

      # Also ensure the file exists and is a regular file (not symlink or directory)
      unless File.file?(requested_path)
        raise ActionController::BadRequest, "File not found or invalid"
      end

      file = klass.new(requested_path)
      # Use an explicit filename that cannot be influenced by user input
      safe_filename = File.basename(requested_path)
  
      send_file(
        file.path,
        disposition: "attachment",
        filename: safe_filename,
        type: Mime[:pdf] # optional: or detect based on klass
      )

    rescue => e
      Rails.logger.warn("Download blocked or failed: #{e.class}: #{e.message}")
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
